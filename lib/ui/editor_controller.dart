import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../app_services.dart';
import '../engine/brushes.dart';
import '../engine/document.dart';
import '../engine/settings.dart';
import '../engine/spiro.dart';
import '../engine/stroke.dart';
import '../engine/textures.dart';

enum EditorTool { brush, fill, picker, spiro }

class RepaintSignal extends ChangeNotifier {
  bool _dead = false;

  void ping() {
    if (!_dead) notifyListeners();
  }

  @override
  void dispose() {
    _dead = true;
    super.dispose();
  }
}

/// Stato dell'editor: strumento, colore, vista, input, spirografo.
class EditorController extends ChangeNotifier {
  final AppServices app;
  final CanvasDocument doc;
  final RepaintSignal repaint = RepaintSignal();

  EditorTool tool = EditorTool.brush;
  BrushPreset brush = brushById('matita_colorata');
  final Map<BrushCategory, BrushPreset> lastOfCategory = {};
  Color color = const Color(0xFF1E88E5);
  final List<Color> recent = [];
  final Map<String, double> _sizes = {};
  final Map<String, double> _opacities = {};
  bool guided = false;
  FillStyle fillStyle = FillStyle.solid;
  bool busy = false;

  // Vista (coordinate schermo = disegno × scale + offset)
  double scale = 1;
  Offset offset = Offset.zero;
  Size viewSize = Size.zero;
  bool _viewReady = false;

  /// Spazio occupato dai pannelli: "Adatta" centra il foglio nell'area libera.
  EdgeInsets viewInsets = EdgeInsets.zero;
  Offset? hover;

  Stroke? current;
  bool stylusSeen = false;

  /// Vero mentre si disegna sul foglio: i pannelli si dissolvono.
  final ValueNotifier<bool> interacting = ValueNotifier<bool>(false);
  final math.Random _rnd = math.Random();

  // Spirografo
  final SpiroRig spiro = SpiroRig();
  bool spiroMoveMode = false;
  bool spiroGuideVisible = true;
  double? _spiroLastAngle;
  Timer? _spiroTimer;
  Offset? _spiroDragStart;
  Offset? _spiroCenterStart;

  Timer? _saveTimer;
  bool _disposed = false;

  EditorController(this.app, this.doc, {EditorTool? initialTool}) {
    for (final c in BrushCategory.values) {
      lastOfCategory[c] = brushesOf(c).first;
    }
    lastOfCategory[BrushCategory.pencils] = brush;
    if (doc.lines != null) guided = true;
    final minSide = math.min(doc.width, doc.height).toDouble();
    spiro.center = Offset(doc.width / 2, doc.height / 2);
    spiro.pitch = minSide * 0.44 / (150 / (2 * math.pi) + 2.5);
    if (initialTool != null) tool = initialTool;
    if (tool == EditorTool.spiro) {
      brush = brushById('gel');
      lastOfCategory[BrushCategory.pens] = brush;
    }
    if (guided) _warmUpRegions();
  }

  bool get spiroAnimating => _spiroTimer != null;

  // -------------------------------------------------------------------------
  // Strumenti e colori

  double get size => _sizes[brush.id] ?? brush.size;
  set size(double v) {
    _sizes[brush.id] = v;
    notifyListeners();
    repaint.ping();
  }

  double get opacity => _opacities[brush.id] ?? brush.opacity;
  set opacity(double v) {
    _opacities[brush.id] = v;
    notifyListeners();
  }

  void selectBrush(BrushPreset b) {
    brush = b;
    lastOfCategory[b.category] = b;
    if (tool != EditorTool.spiro || b.eraser) {
      stopSpiroAnim();
      tool = EditorTool.brush;
    }
    notifyListeners();
    repaint.ping();
  }

  void selectTool(EditorTool t) {
    if (t != EditorTool.spiro) stopSpiroAnim();
    if (t == EditorTool.spiro && brush.eraser) brush = lastOfCategory[BrushCategory.pens] ?? brushById('gel');
    tool = t;
    notifyListeners();
    repaint.ping();
  }

  void setColor(Color c) {
    color = c;
    recent.removeWhere((x) => x.toARGB32() == c.toARGB32());
    recent.insert(0, c);
    if (recent.length > 16) recent.removeLast();
    notifyListeners();
  }

  void setGuided(bool g) {
    guided = g;
    notifyListeners();
    if (g) _warmUpRegions();
  }

  void setFillStyle(FillStyle s) {
    fillStyle = s;
    notifyListeners();
  }

  void _warmUpRegions() {
    if (doc.hasLineRegions) {
      doc.ensureLabels(app.settings.lineThreshold, app.settings.gapClose);
    }
  }

  void settingsChanged() {
    if (guided) _warmUpRegions();
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Vista

  void layout(Size s) {
    if (s.width <= 0 || s.height <= 0) return;
    if (!_viewReady) {
      viewSize = s;
      _fitValues();
      _viewReady = true;
    } else if (s != viewSize) {
      offset += Offset((s.width - viewSize.width) / 2, (s.height - viewSize.height) / 2);
      viewSize = s;
    }
  }

  void _fitValues() {
    const m = 16.0;
    final ins = viewInsets;
    final availW = math.max(100.0, viewSize.width - ins.horizontal - m * 2);
    final availH = math.max(100.0, viewSize.height - ins.vertical - m * 2);
    final sc = math.min(availW / doc.width, availH / doc.height);
    scale = sc.clamp(0.02, 8.0);
    offset = Offset(
      ins.left + m + (availW - doc.width * scale) / 2,
      ins.top + m + (availH - doc.height * scale) / 2,
    );
  }

  void fit() {
    _fitValues();
    repaint.ping();
  }

  Offset toDoc(Offset p) => (p - offset) / scale;

  void zoomAt(Offset focal, double factor) {
    final ns = (scale * factor).clamp(0.02, 24.0);
    final d = toDoc(focal);
    scale = ns;
    offset = focal - d * ns;
    repaint.ping();
  }

  void panBy(Offset d) {
    offset += d;
    repaint.ping();
  }

  void setView(double s, Offset o) {
    scale = s.clamp(0.02, 24.0);
    offset = o;
    repaint.ping();
  }

  void setHover(Offset? p) {
    hover = p;
    repaint.ping();
  }

  double pressureOf(PointerEvent e) {
    if (e.kind != PointerDeviceKind.stylus && e.kind != PointerDeviceKind.invertedStylus) return 1.0;
    final mn = e.pressureMin, mx = e.pressureMax;
    var p = mx > mn ? (e.pressure - mn) / (mx - mn) : e.pressure;
    p = p.clamp(0.0, 1.0);
    return math.pow(p, app.settings.pressureCurve).toDouble().clamp(0.05, 1.0);
  }

  // -------------------------------------------------------------------------
  // Input

  void beginInput(Offset screen, double p, {bool invertedPen = false}) {
    final d = toDoc(screen);
    switch (tool) {
      case EditorTool.brush:
        _beginStroke(d, p, invertedPen: invertedPen);
        break;
      case EditorTool.fill:
        break;
      case EditorTool.picker:
        pickAt(d);
        break;
      case EditorTool.spiro:
        if (invertedPen) {
          _beginStroke(d, p, invertedPen: true);
        } else {
          _spiroBegin(d);
        }
        break;
    }
  }

  void _beginStroke(Offset d, double p, {bool invertedPen = false}) {
    final b = invertedPen ? brushById('gomma') : brush;
    final s = Stroke(
      brush: b,
      color: color,
      size: invertedPen ? (_sizes[b.id] ?? b.size) : size,
      opacity: invertedPen ? b.opacity : opacity,
      seed: _rnd.nextInt(1 << 30),
    );
    s.add(StrokePoint(d.dx, d.dy, p));
    if (guided) {
      s.clipPending = true;
      final st = app.settings;
      s.clipFuture = doc
          .regionAt(d, threshold: st.lineThreshold, gap: st.gapClose, tolerance: st.fillTolerance)
          .then((r) {
        s.clip = r;
        s.clipPending = false;
        if (r == null) s.blocked = true;
        repaint.ping();
        return r;
      });
    }
    current = s;
    repaint.ping();
  }

  void moveInput(Offset screen, double p) {
    final d = toDoc(screen);
    switch (tool) {
      case EditorTool.brush:
        _moveStroke(d, p);
        break;
      case EditorTool.fill:
        break;
      case EditorTool.picker:
        break;
      case EditorTool.spiro:
        if (current != null && _spiroLastAngle == null && !spiroMoveMode) {
          _moveStroke(d, p); // gomma della penna
        } else {
          _spiroMove(d);
        }
        break;
    }
  }

  void _moveStroke(Offset d, double p) {
    final s = current;
    if (s == null) return;
    final last = s.points.last;
    final k = app.settings.smoothing.clamp(0.0, 0.9);
    final nx = last.x + (d.dx - last.x) * (1 - k);
    final ny = last.y + (d.dy - last.y) * (1 - k);
    final np = last.p + (p - last.p) * 0.6;
    if ((Offset(nx, ny) - last.o).distance < 0.6 / scale.clamp(0.5, 4.0)) return;
    s.add(StrokePoint(nx, ny, np));
    repaint.ping();
  }

  void endInput(Offset screen, {required bool tap}) {
    final d = toDoc(screen);
    switch (tool) {
      case EditorTool.brush:
        _endStroke(d, tap: tap);
        break;
      case EditorTool.fill:
        fillAt(d);
        break;
      case EditorTool.picker:
        pickAt(d);
        break;
      case EditorTool.spiro:
        if (current != null && _spiroLastAngle == null && !spiroMoveMode) {
          _endStroke(d, tap: false);
        } else {
          _spiroEnd();
        }
        break;
    }
  }

  void _endStroke(Offset d, {required bool tap}) {
    final s = current;
    if (s == null) return;
    current = null;
    if (guided && tap && app.settings.tapToFill && !s.brush.eraser) {
      fillAt(d, asBrush: s.brush);
      repaint.ping();
      return;
    }
    final last = s.points.last;
    if ((d - last.o).distance > 0.5) s.add(StrokePoint(d.dx, d.dy, last.p));
    doc.commit(StrokeOp(s), app.textures, _afterCommit);
    repaint.ping();
  }

  void cancelInput() {
    current = null;
    _spiroLastAngle = null;
    _spiroDragStart = null;
    repaint.ping();
  }

  Future<void> fillAt(Offset d, {BrushPreset? asBrush}) async {
    final st = app.settings;
    busy = true;
    notifyListeners();
    try {
      final r = await doc.regionAt(d, threshold: st.lineThreshold, gap: st.gapClose, tolerance: st.fillTolerance);
      if (r == null || _disposed) return;
      final b = asBrush;
      final FillStyle style;
      if (b == null) {
        style = fillStyle;
      } else {
        style = b.texture != TextureKind.none ? FillStyle.texture : FillStyle.solid;
      }
      final op = FillOp(
        region: r,
        color: color,
        opacity: b == null ? 1.0 : opacity,
        style: style,
        texture: b?.texture ?? TextureKind.crayon,
        origin: d,
        blend: b?.blend ?? BlendMode.srcOver,
      );
      doc.commit(op, app.textures, _afterCommit);
      repaint.ping();
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> pickAt(Offset d) async {
    final c = await doc.colorAt(d);
    if (c != null && !_disposed) setColor(c);
  }

  void _afterCommit() {
    if (_disposed) return;
    repaint.ping();
    notifyListeners();
    _scheduleSave();
  }

  Future<void> undo() async {
    stopSpiroAnim();
    current = null;
    await doc.undo();
    _afterCommit();
  }

  Future<void> redo() async {
    await doc.redo();
    _afterCommit();
  }

  void clearAll() {
    stopSpiroAnim();
    doc.commit(ClearOp(), app.textures, _afterCommit);
    repaint.ping();
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 3), () {
      save();
    });
  }

  Future<void> save() async {
    _saveTimer?.cancel();
    await app.store.save(doc);
  }

  // -------------------------------------------------------------------------
  // Spirografo

  Stroke _newSpiroStroke() {
    final b = brush.eraser ? brushById('gel') : brush;
    return Stroke(
      brush: b,
      color: color,
      size: _sizes[b.id] ?? b.size,
      opacity: _opacities[b.id] ?? b.opacity,
      seed: _rnd.nextInt(1 << 30),
    );
  }

  void _addSpiroPoint() {
    final p = spiro.penAt(spiro.s);
    current?.add(StrokePoint(p.dx, p.dy, 1));
  }

  void _spiroBegin(Offset d) {
    stopSpiroAnim();
    if (spiroMoveMode) {
      _spiroDragStart = d;
      _spiroCenterStart = spiro.center;
      return;
    }
    _spiroLastAngle = math.atan2(d.dy - spiro.center.dy, d.dx - spiro.center.dx);
    current = _newSpiroStroke();
    _addSpiroPoint();
    repaint.ping();
  }

  void _spiroMove(Offset d) {
    if (spiroMoveMode) {
      final st = _spiroDragStart, cs = _spiroCenterStart;
      if (st != null && cs != null) {
        spiro.center = cs + (d - st);
        repaint.ping();
      }
      return;
    }
    final last = _spiroLastAngle;
    if (last == null) return;
    final a = math.atan2(d.dy - spiro.center.dy, d.dx - spiro.center.dx);
    var da = a - last;
    while (da > math.pi) {
      da -= 2 * math.pi;
    }
    while (da < -math.pi) {
      da += 2 * math.pi;
    }
    _spiroLastAngle = a;
    _spiroAdvance(da / (2 * math.pi) * spiro.track.length);
  }

  void _spiroAdvance(double ds) {
    if (ds == 0) return;
    final step = spiro.step;
    final n = (ds.abs() / step).ceil().clamp(1, 400000);
    final inc = ds / n;
    for (var i = 0; i < n; i++) {
      spiro.s += inc;
      _addSpiroPoint();
    }
    repaint.ping();
  }

  void _spiroEnd() {
    if (spiroMoveMode) {
      _spiroDragStart = null;
      notifyListeners();
      return;
    }
    _spiroLastAngle = null;
    final s = current;
    current = null;
    if (s != null && s.points.length > 1) {
      doc.commit(StrokeOp(s), app.textures, _afterCommit);
    }
    repaint.ping();
  }

  /// Disegna la figura completa con un'animazione.
  void spiroDrawAll({bool instant = false}) {
    stopSpiroAnim();
    current = _newSpiroStroke();
    _addSpiroPoint();
    final total = spiro.closingLength;
    if (instant) {
      _spiroAdvance(total);
      _finishSpiroStroke();
      return;
    }
    var done = 0.0;
    final perTick = total / 150;
    _spiroTimer = Timer.periodic(const Duration(milliseconds: 16), (t) {
      final ds = math.min(perTick, total - done);
      _spiroAdvance(ds);
      done += ds;
      if (done >= total - 1e-9) {
        t.cancel();
        _spiroTimer = null;
        _finishSpiroStroke();
      }
    });
    notifyListeners();
  }

  void _finishSpiroStroke() {
    final s = current;
    current = null;
    if (s != null && s.points.length > 1) {
      doc.commit(StrokeOp(s), app.textures, _afterCommit);
    }
    repaint.ping();
    if (!_disposed) notifyListeners();
  }

  void stopSpiroAnim() {
    final t = _spiroTimer;
    if (t != null) {
      t.cancel();
      _spiroTimer = null;
      _finishSpiroStroke();
    }
  }

  void spiroSkipTeeth(int n) {
    spiro.s += n;
    repaint.ping();
    notifyListeners();
  }

  void spiroChanged() {
    spiro.ensureValid();
    repaint.ping();
    notifyListeners();
  }

  void spiroCenterOnPage() {
    spiro.center = Offset(doc.width / 2, doc.height / 2);
    repaint.ping();
  }

  void toggleSpiroMove() {
    spiroMoveMode = !spiroMoveMode;
    notifyListeners();
  }

  bool get penOnly {
    final m = app.settings.penMode;
    return m == PenMode.penOnly || (m == PenMode.auto && stylusSeen);
  }

  @override
  void dispose() {
    _disposed = true;
    _saveTimer?.cancel();
    _spiroTimer?.cancel();
    repaint.dispose();
    interacting.dispose();
    super.dispose();
  }
}
