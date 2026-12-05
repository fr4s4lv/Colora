import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show compute;

import 'fill.dart';
import 'paper.dart';
import 'stroke.dart';
import 'textures.dart';
import 'util.dart';

enum LinePlacement { above, below }

/// Un disegno aperto: carta, livello colore, disegno al tratto importato.
class CanvasDocument {
  final String id;
  String name;
  final int width, height;
  PaperType paper;

  /// Livello del colore (trasparente dove non si è dipinto).
  ui.Image paint;

  /// Disegno da colorare / immagine importata (opaca, su bianco).
  ui.Image? lines;
  LinePlacement linePlacement;
  bool linesVisible = true;

  ui.Image? paperImage;

  final List<ui.Image> _undo = [];
  final List<ui.Image> _redo = [];
  /// Passi di annullamento: limitati da un budget di memoria (~400 MB).
  int get maxUndo => (400 * 1024 * 1024 ~/ (width * height * 4)).clamp(6, 30).toInt();

  /// Operazioni in attesa di essere fuse nel livello colore.
  final List<PaintOp> pending = [];
  Future<void> _chain = Future<void>.value();

  int revision = 0;
  bool dirty = false;
  bool linesDirty = false;

  CanvasDocument({
    required this.id,
    required this.name,
    required this.width,
    required this.height,
    required this.paper,
    required this.paint,
    this.lines,
    this.linePlacement = LinePlacement.above,
  });

  static String newId() => DateTime.now().microsecondsSinceEpoch.toString();

  static Future<CanvasDocument> create({
    required String name,
    required int width,
    required int height,
    required PaperType paper,
    required BrushTextures textures,
    ui.Image? lines,
    LinePlacement placement = LinePlacement.above,
  }) async {
    final blank = await renderImage(width, height, (_) {});
    final d = CanvasDocument(
      id: newId(),
      name: name,
      width: width,
      height: height,
      paper: paper,
      paint: blank,
      lines: lines,
      linePlacement: placement,
    );
    d.dirty = true;
    d.linesDirty = lines != null;
    await d.rebuildPaper(textures);
    return d;
  }

  Rect get rect => Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;

  Future<void> rebuildPaper(BrushTextures tex) async {
    final old = paperImage;
    paperImage = await renderImage(width, height, (c) => paintPaper(c, rect, paper, tex));
    old?.dispose();
  }

  Future<void> setPaper(PaperType p, BrushTextures tex) async {
    paper = p;
    dirty = true;
    await rebuildPaper(tex);
  }

  /// Aggiunge un'operazione: viene mostrata subito e fusa nel livello colore
  /// in sequenza, senza bloccare l'interfaccia.
  Future<void> commit(PaintOp op, BrushTextures tex, void Function() onDone) {
    pending.add(op);
    _chain = _chain.then((_) async {
      try {
        await op.ready;
        if (op.isNoop) return;
        final base = paint;
        final img = await renderImage(width, height, (c) {
          c.drawImage(base, Offset.zero, Paint());
          op.paint(c, tex);
        });
        _undo.add(base);
        if (_undo.length > maxUndo) _undo.removeAt(0).dispose();
        for (final r in _redo) {
          r.dispose();
        }
        _redo.clear();
        paint = img;
        revision++;
        dirty = true;
      } finally {
        pending.remove(op);
        op.dispose();
        onDone();
      }
    });
    return _chain;
  }

  Future<void> undo() async {
    await _chain;
    if (_undo.isEmpty) return;
    _redo.add(paint);
    paint = _undo.removeLast();
    revision++;
    dirty = true;
  }

  Future<void> redo() async {
    await _chain;
    if (_redo.isEmpty) return;
    _undo.add(paint);
    paint = _redo.removeLast();
    revision++;
    dirty = true;
  }

  Future<void> idle() => _chain;

  void setLines(ui.Image? img) {
    lines = img;
    linesDirty = true;
    dirty = true;
    _labelsFuture = null;
    _regionCache.clear();
    _compRev = -1;
  }

  // -------------------------------------------------------------------------
  // Composizione, esportazione, riempimenti

  void drawComposite(Canvas c, {required bool withPaper, bool whiteBase = false}) {
    if (whiteBase) {
      c.drawRect(rect, Paint()..color = const Color(0xFFFFFFFF));
    } else if (withPaper && paperImage != null && paper != PaperType.transparent) {
      c.drawImage(paperImage!, Offset.zero, Paint());
    }
    final l = linesVisible ? lines : null;
    if (l != null && linePlacement == LinePlacement.below) {
      c.drawImage(l, Offset.zero, Paint());
    }
    c.drawImage(paint, Offset.zero, Paint());
    if (l != null && linePlacement == LinePlacement.above) {
      c.drawImage(l, Offset.zero, Paint()..blendMode = BlendMode.multiply);
    }
  }

  Future<ui.Image> compositeImage({bool withPaper = true, int? maxSide}) async {
    await idle();
    var w = width, h = height;
    double s = 1;
    if (maxSide != null && (w > maxSide || h > maxSide)) {
      s = maxSide / (w > h ? w : h);
      w = (w * s).round();
      h = (h * s).round();
    }
    return renderImage(w, h, (c) {
      c.scale(s);
      drawComposite(c, withPaper: withPaper);
    });
  }

  Future<Uint8List> exportPng({bool withPaper = true}) async {
    final img = await compositeImage(withPaper: withPaper);
    final bytes = await encodePng(img);
    img.dispose();
    return bytes;
  }

  Uint8List? _compBytes;
  int _compRev = -1;

  /// Pixel dell'immagine composta su fondo bianco (per secchiello e contagocce).
  Future<Uint8List> compositeBytes() async {
    await idle();
    final cached = _compBytes;
    if (cached != null && _compRev == revision) return cached;
    final rev = revision;
    final img = await renderImage(width, height, (c) => drawComposite(c, withPaper: false, whiteBase: true));
    final bytes = await rawRgba(img);
    img.dispose();
    _compBytes = bytes;
    _compRev = rev;
    return bytes;
  }

  Future<Color?> colorAt(Offset p) async {
    final x = p.dx.floor(), y = p.dy.floor();
    if (x < 0 || y < 0 || x >= width || y >= height) return null;
    final b = await compositeBytes();
    final i = (y * width + x) * 4;
    return Color.fromARGB(255, b[i], b[i + 1], b[i + 2]);
  }

  Future<LabelMap?>? _labelsFuture;
  String _labelsKey = '';

  /// Zone delimitate: dalle linee del disegno importato oppure, se manca,
  /// dai tratti scuri disegnati sul foglio.
  Future<LabelMap?> ensureLabels(int threshold, int gap) {
    final l = hasLineRegions ? lines : null;
    final key = l != null ? 'L-$threshold-$gap' : 'C$revision-$gap';
    final existing = _labelsFuture;
    if (existing != null && _labelsKey == key) return existing;
    _labelsKey = key;
    _regionCache.clear();
    final f = () async {
      final bytes = l != null ? await rawRgba(l) : await compositeBytes();
      final th = l != null ? threshold : 70;
      final LabelMap m = await compute(computeLabels, LabelJob(bytes, width, height, th, gap));
      return m;
    }();
    _labelsFuture = f;
    return f;
  }

  final Map<int, Region> _regionCache = {};
  LabelMap? _regionCacheMap;
  int _regionGrow = 2;

  bool get hasLineRegions => lines != null && linesVisible;

  /// Zona del disegno nel punto [p]. Con un disegno al tratto usa le linee;
  /// altrimenti cerca l'area di colore simile (secchiello classico).
  Future<Region?> regionAt(Offset p,
      {required int threshold, required int gap, required int tolerance, int grow = 2, bool byColor = false}) async {
    final x = p.dx.floor(), y = p.dy.floor();
    if (x < 0 || y < 0 || x >= width || y >= height) return null;
    if (!byColor) {
      final m = await ensureLabels(threshold, gap);
      if (m == null) return null;
      final label = m.findNear(x, y, 14);
      if (label <= 0) return null;
      if (grow != _regionGrow) {
        _regionCache.clear();
        _regionGrow = grow;
      }
      final cached = _regionCache.remove(label);
      if (cached != null && identical(_regionCacheMap, m)) {
        _regionCache[label] = cached; // in fondo = usata di recente
        return cached;
      }
      if (!identical(_regionCacheMap, m)) {
        _regionCache.clear();
        _regionCacheMap = m;
      }
      final region = await buildLabelRegion(m, label, gap + grow);
      _regionCache[label] = region;
      while (_regionCache.length > 8) {
        _regionCache.remove(_regionCache.keys.first);
      }
      return region;
    }
    final bytes = await compositeBytes();
    final FloodResult? res = await compute(floodByColor, FloodJob(bytes, width, height, x, y, tolerance));
    if (res == null) return null;
    final img = await imageFromRgba(res.rgba, res.w, res.h);
    return Region(img, Rect.fromLTWH(res.x0.toDouble(), res.y0.toDouble(), res.w.toDouble(), res.h.toDouble()));
  }

  void disposeAll() {
    for (final i in _undo) {
      i.dispose();
    }
    for (final i in _redo) {
      i.dispose();
    }
    _undo.clear();
    _redo.clear();
  }
}
