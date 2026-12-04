import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

/// Crea un'immagine da pixel RGBA (8 bit per canale).
/// Per maschere e texture si usano pixel neri (RGB = 0) con alfa variabile:
/// in questo modo il risultato è identico sia con alfa premoltiplicato sia senza.
Future<ui.Image> imageFromRgba(Uint8List px, int w, int h) {
  final c = Completer<ui.Image>();
  ui.decodeImageFromPixels(px, w, h, ui.PixelFormat.rgba8888, (img) {
    c.complete(img);
  });
  return c.future;
}

/// Decodifica PNG/JPEG/GIF/WebP/BMP/HEIC (dove supportato dalla piattaforma).
Future<ui.Image> decodeImageBytes(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  codec.dispose();
  return frame.image;
}

Future<Uint8List> encodePng(ui.Image img) async {
  final bd = await img.toByteData(format: ui.ImageByteFormat.png);
  return bd!.buffer.asUint8List(bd.offsetInBytes, bd.lengthInBytes);
}

Future<Uint8List> rawRgba(ui.Image img) async {
  final bd = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
  return bd!.buffer.asUint8List(bd.offsetInBytes, bd.lengthInBytes);
}

/// Disegna con [draw] su una tela w×h e restituisce l'immagine risultante.
Future<ui.Image> renderImage(int w, int h, void Function(ui.Canvas c) draw) async {
  final rec = ui.PictureRecorder();
  final canvas = ui.Canvas(rec, ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()));
  draw(canvas);
  final pic = rec.endRecording();
  final img = await pic.toImage(w, h);
  pic.dispose();
  return img;
}

double smoothstep(double a, double b, double x) {
  final t = ((x - a) / (b - a)).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

int gcd(int a, int b) {
  a = a.abs();
  b = b.abs();
  while (b != 0) {
    final t = a % b;
    a = b;
    b = t;
  }
  return a;
}
