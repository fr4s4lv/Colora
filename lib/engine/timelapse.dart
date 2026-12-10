import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'util.dart';

/// Registrazione del disegno: un fotogramma ridotto dopo ogni tratto,
/// per rivederne la nascita e farne una GIF animata.
class Timelapse {
  static const maxSide = 540;
  static const maxFrames = 600;

  final List<Uint8List> frames = [];
  bool dirty = false;

  bool _busy = false;
  Future<Uint8List?> Function()? _pending;

  /// Aggiunge un fotogramma prodotto da [grab] (PNG già codificato).
  /// Se una cattura è in corso, tiene solo l'ultima richiesta.
  void capture(Future<Uint8List?> Function() grab) {
    if (_busy) {
      _pending = grab;
      return;
    }
    _run(grab);
  }

  Future<void> _run(Future<Uint8List?> Function() grab) async {
    _busy = true;
    try {
      final f = await grab();
      if (f != null) _add(f);
    } catch (_) {
      // un fotogramma perso non è grave
    } finally {
      _busy = false;
      final p = _pending;
      _pending = null;
      if (p != null) _run(p);
    }
  }

  void _add(Uint8List f) {
    frames.add(f);
    if (frames.length > maxFrames) {
      // dimezza tenendo il primo e l'ultimo: il ritmo resta uniforme
      final last = frames.last;
      final kept = <Uint8List>[for (var i = 0; i < frames.length - 1; i += 2) frames[i]];
      frames
        ..clear()
        ..addAll(kept)
        ..add(last);
    }
    dirty = true;
  }

  Future<void> idle() async {
    while (_busy) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  }

  void clear() {
    frames.clear();
    dirty = true;
  }

  // --- File: «PTL1», numero di fotogrammi, poi lunghezza + PNG di ciascuno

  Future<void> save(File f) async {
    await idle();
    if (frames.isEmpty) {
      if (await f.exists()) await f.delete();
      dirty = false;
      return;
    }
    final b = BytesBuilder(copy: false);
    final head = ByteData(8)
      ..setUint32(0, 0x50544C31)
      ..setUint32(4, frames.length);
    b.add(head.buffer.asUint8List());
    for (final fr in frames) {
      b.add((ByteData(4)..setUint32(0, fr.length)).buffer.asUint8List());
      b.add(fr);
    }
    await f.writeAsBytes(b.takeBytes(), flush: true);
    dirty = false;
  }

  Future<void> load(File f) async {
    frames.clear();
    if (!await f.exists()) return;
    try {
      final data = await f.readAsBytes();
      final bd = ByteData.sublistView(data);
      if (data.length < 8 || bd.getUint32(0) != 0x50544C31) return;
      final n = bd.getUint32(4);
      var o = 8;
      for (var i = 0; i < n && o + 4 <= data.length; i++) {
        final len = bd.getUint32(o);
        o += 4;
        if (o + len > data.length) break;
        frames.add(Uint8List.sublistView(data, o, o + len));
        o += len;
      }
    } catch (_) {
      frames.clear();
    }
    dirty = false;
  }
}

/// Helper: PNG ridotto dell'immagine composta.
Future<Uint8List?> timelapseFrame(Future<ui.Image> Function(int maxSide) composite) async {
  final img = await composite(Timelapse.maxSide);
  try {
    return await encodePng(img);
  } finally {
    img.dispose();
  }
}
