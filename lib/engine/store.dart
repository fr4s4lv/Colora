import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import 'document.dart';
import 'paper.dart';
import 'textures.dart';
import 'util.dart';

class ArtworkMeta {
  final String id;
  String name;
  final int width, height;
  String paper;
  bool hasLines;
  String linePlacement;
  bool linesVisible;
  DateTime modified;

  /// Cartella della galleria ('' = nessuna).
  String folder;

  ArtworkMeta({
    required this.id,
    required this.name,
    required this.width,
    required this.height,
    required this.paper,
    required this.hasLines,
    required this.linePlacement,
    required this.linesVisible,
    required this.modified,
    this.folder = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'width': width,
        'height': height,
        'paper': paper,
        'hasLines': hasLines,
        'linePlacement': linePlacement,
        'linesVisible': linesVisible,
        'modified': modified.toIso8601String(),
        if (folder.isNotEmpty) 'folder': folder,
      };

  static ArtworkMeta fromJson(Map<String, dynamic> j) => ArtworkMeta(
        id: j['id'] as String,
        name: (j['name'] as String?) ?? 'Disegno',
        width: (j['width'] as num).toInt(),
        height: (j['height'] as num).toInt(),
        paper: (j['paper'] as String?) ?? 'white',
        hasLines: (j['hasLines'] as bool?) ?? false,
        linePlacement: (j['linePlacement'] as String?) ?? 'above',
        linesVisible: (j['linesVisible'] as bool?) ?? true,
        modified: DateTime.tryParse((j['modified'] as String?) ?? '') ?? DateTime.now(),
        folder: (j['folder'] as String?) ?? '',
      );
}

/// Archivio delle opere: una cartella per opera con PNG e metadati.
class ArtworkStore extends ChangeNotifier {
  final Directory root;
  final List<ArtworkMeta> items = [];
  Future<void> _saving = Future<void>.value();

  ArtworkStore(this.root);

  /// Cartelle della galleria, anche vuote, nell'ordine in cui sono state create.
  final List<String> folders = [];
  File get _foldersFile => File('${root.path}/cartelle.json');

  Future<void> init() async {
    if (!await root.exists()) await root.create(recursive: true);
    try {
      if (await _foldersFile.exists()) {
        final j = jsonDecode(await _foldersFile.readAsString());
        if (j is List) folders.addAll(j.map((e) => e.toString()));
      }
    } catch (_) {}
    await reload();
  }

  Future<void> _saveFolders() async {
    try {
      await _foldersFile.writeAsString(jsonEncode(folders), flush: true);
    } catch (_) {}
  }

  Future<void> _writeMeta(ArtworkMeta m) =>
      File('${dirOf(m.id).path}/meta.json').writeAsString(jsonEncode(m.toJson()), flush: true);

  Future<void> createFolder(String name) async {
    if (name.isEmpty || folders.contains(name)) return;
    folders.add(name);
    await _saveFolders();
    notifyListeners();
  }

  Future<void> renameFolder(String old, String name) async {
    if (name.isEmpty || old == name || folders.contains(name)) return;
    final i = folders.indexOf(old);
    if (i < 0) return;
    folders[i] = name;
    for (final m in items.where((m) => m.folder == old)) {
      m.folder = name;
      await _writeMeta(m);
    }
    await _saveFolders();
    notifyListeners();
  }

  /// Elimina la cartella: le opere che conteneva tornano fuori, non vengono cancellate.
  Future<void> deleteFolder(String name) async {
    folders.remove(name);
    for (final m in items.where((m) => m.folder == name)) {
      m.folder = '';
      await _writeMeta(m);
    }
    await _saveFolders();
    notifyListeners();
  }

  Future<void> moveToFolder(ArtworkMeta m, String folder) async {
    if (folder.isNotEmpty && !folders.contains(folder)) {
      folders.add(folder);
      await _saveFolders();
    }
    m.folder = folder;
    await _writeMeta(m);
    notifyListeners();
  }

  Future<void> reload() async {
    items.clear();
    await for (final e in root.list()) {
      if (e is! Directory) continue;
      final f = File('${e.path}/meta.json');
      if (!await f.exists()) continue;
      try {
        final j = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
        final m = ArtworkMeta.fromJson(j);
        items.add(m);
        if (m.folder.isNotEmpty && !folders.contains(m.folder)) folders.add(m.folder);
      } catch (_) {}
    }
    items.sort((a, b) => b.modified.compareTo(a.modified));
    notifyListeners();
  }

  Directory dirOf(String id) => Directory('${root.path}/$id');
  File thumbFile(String id) => File('${root.path}/$id/thumb.png');

  Future<void> save(CanvasDocument d) {
    _saving = _saving.then((_) => _save(d)).catchError((Object e) {
      debugPrint('Salvataggio non riuscito: $e');
    });
    return _saving;
  }

  Future<void> _save(CanvasDocument d) async {
    await d.idle();
    final dir = dirOf(d.id);
    if (!await dir.exists()) await dir.create(recursive: true);
    final paintImg = d.paint;
    final paintPng = await encodePng(paintImg);
    await File('${dir.path}/paint.png').writeAsBytes(paintPng, flush: true);
    final l = d.lines;
    final linesFile = File('${dir.path}/lines.png');
    if (l != null && (d.linesDirty || !await linesFile.exists())) {
      await linesFile.writeAsBytes(await encodePng(l), flush: true);
      d.linesDirty = false;
    } else if (l == null && await linesFile.exists()) {
      await linesFile.delete();
    }
    final thumb = await d.compositeImage(maxSide: 420);
    await thumbFile(d.id).writeAsBytes(await encodePng(thumb), flush: true);
    thumb.dispose();
    final meta = ArtworkMeta(
      id: d.id,
      name: d.name,
      width: d.width,
      height: d.height,
      paper: d.paper.name,
      hasLines: l != null,
      linePlacement: d.linePlacement.name,
      linesVisible: d.linesVisible,
      modified: DateTime.now(),
      folder: items.where((m) => m.id == d.id).firstOrNull?.folder ?? '',
    );
    await File('${dir.path}/meta.json').writeAsString(jsonEncode(meta.toJson()), flush: true);
    d.dirty = false;
    items.removeWhere((m) => m.id == d.id);
    items.insert(0, meta);
    notifyListeners();
  }

  Future<CanvasDocument> open(ArtworkMeta m, BrushTextures tex) async {
    final dir = dirOf(m.id);
    ui.Image paintImg;
    final pf = File('${dir.path}/paint.png');
    if (await pf.exists()) {
      paintImg = await decodeImageBytes(await pf.readAsBytes());
    } else {
      paintImg = await renderImage(m.width, m.height, (_) {});
    }
    ui.Image? lines;
    final lf = File('${dir.path}/lines.png');
    if (m.hasLines && await lf.exists()) {
      lines = await decodeImageBytes(await lf.readAsBytes());
    }
    final d = CanvasDocument(
      id: m.id,
      name: m.name,
      width: m.width,
      height: m.height,
      paper: PaperType.values.firstWhere((p) => p.name == m.paper, orElse: () => PaperType.white),
      paint: paintImg,
      lines: lines,
      linePlacement: m.linePlacement == 'below' ? LinePlacement.below : LinePlacement.above,
    );
    d.linesVisible = m.linesVisible;
    await d.rebuildPaper(tex);
    return d;
  }

  Future<void> delete(String id) async {
    final dir = dirOf(id);
    if (await dir.exists()) await dir.delete(recursive: true);
    items.removeWhere((m) => m.id == id);
    notifyListeners();
  }

  Future<void> rename(ArtworkMeta m, String name) async {
    m.name = name;
    final f = File('${dirOf(m.id).path}/meta.json');
    await f.writeAsString(jsonEncode(m.toJson()), flush: true);
    notifyListeners();
  }

  Future<void> duplicate(ArtworkMeta m) async {
    final id = CanvasDocument.newId();
    final src = dirOf(m.id);
    final dst = dirOf(id);
    await dst.create(recursive: true);
    for (final name in ['paint.png', 'lines.png', 'thumb.png']) {
      final f = File('${src.path}/$name');
      if (await f.exists()) await f.copy('${dst.path}/$name');
    }
    final copy = ArtworkMeta.fromJson(m.toJson()..['id'] = id);
    copy.name = '${m.name} (copia)';
    copy.modified = DateTime.now();
    await File('${dst.path}/meta.json').writeAsString(jsonEncode(copy.toJson()), flush: true);
    items.insert(0, copy);
    notifyListeners();
  }

  Future<Uint8List?> exportBytes(ArtworkMeta m, BrushTextures tex) async {
    final d = await open(m, tex);
    final b = await d.exportPng();
    return b;
  }
}
