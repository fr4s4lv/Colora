import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:ui';

import 'stroke.dart';
import 'textures.dart';
import 'util.dart';

enum SelectShape { rettangolo, lazo }

/// Porzione di un livello sollevata dalla selezione: si sposta, ruota, ingrandisce
/// e alla fine si fonde nel livello come un'unica operazione (annullabile).
class FloatingSelection extends PaintOp {
  final ui.Image image;
  final Rect src;
  final Path path;
  bool copy;
  Offset move = Offset.zero;
  double scale = 1;
  double angle = 0;
  bool flipX = false, flipY = false;
  bool _disposed = false;

  FloatingSelection(this.image, this.src, this.path, {this.copy = false});

  static Future<FloatingSelection?> lift(ui.Image layer, Path path, {bool copy = false}) async {
    final b = path.getBounds().intersect(Offset.zero & Size(layer.width.toDouble(), layer.height.toDouble()));
    if (b.isEmpty || b.width < 2 || b.height < 2) return null;
    final bi = b.inflate(1);
    final r = Rect.fromLTRB(bi.left.floorToDouble(), bi.top.floorToDouble(), bi.right.ceilToDouble(), bi.bottom.ceilToDouble());
    final img = await renderImage(r.width.toInt(), r.height.toInt(), (c) {
      c.translate(-r.left, -r.top);
      c.clipPath(path);
      c.drawImage(layer, Offset.zero, Paint());
    });
    return FloatingSelection(img, r, path, copy: copy);
  }

  Offset get center => src.center + move;

  /// Matrice che porta dal posto d'origine a quello attuale.
  Float64List get matrix {
    final m = Matrix4Lite.translation(center.dx, center.dy)
      ..rotate(angle)
      ..scale(flipX ? -scale : scale, flipY ? -scale : scale)
      ..translate(-src.center.dx, -src.center.dy);
    return m.values;
  }

  /// Punto del disegno riportato nel riferimento d'origine.
  Offset toSource(Offset p) {
    var v = p - center;
    final co = math.cos(-angle), si = math.sin(-angle);
    v = Offset(v.dx * co - v.dy * si, v.dx * si + v.dy * co);
    v = Offset(v.dx / (flipX ? -scale : scale), v.dy / (flipY ? -scale : scale));
    return v + src.center;
  }

  Offset fromSource(Offset p) {
    var v = p - src.center;
    v = Offset(v.dx * (flipX ? -scale : scale), v.dy * (flipY ? -scale : scale));
    final co = math.cos(angle), si = math.sin(angle);
    v = Offset(v.dx * co - v.dy * si, v.dx * si + v.dy * co);
    return v + center;
  }

  List<Offset> get corners => [src.topLeft, src.topRight, src.bottomRight, src.bottomLeft].map(fromSource).toList();

  /// Maniglia di rotazione: sopra il lato superiore.
  Offset rotationHandle(double gap) {
    final top = Offset((src.left + src.right) / 2, src.top);
    final up = fromSource(top) - center;
    final dir = up.distance == 0 ? const Offset(0, -1) : up / up.distance;
    return fromSource(top) + dir * gap;
  }

  bool get identity => move == Offset.zero && scale == 1 && angle == 0 && !flipX && !flipY;

  @override
  Future<void> get ready => Future<void>.value();

  @override
  bool get isNoop => _disposed || (identity && !copy);

  @override
  void paint(Canvas c, BrushTextures tex) {
    if (_disposed) return;
    if (!copy) c.drawPath(path, Paint()..blendMode = BlendMode.clear);
    c.save();
    c.transform(matrix);
    c.drawImage(image, src.topLeft, Paint()..filterQuality = FilterQuality.high);
    c.restore();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    image.dispose();
  }
}

/// Cancella la zona selezionata.
class ErasePathOp extends PaintOp {
  final Path path;
  ErasePathOp(this.path);
  @override
  Future<void> get ready => Future<void>.value();
  @override
  bool get isNoop => false;
  @override
  void paint(Canvas c, BrushTextures tex) => c.drawPath(path, Paint()..blendMode = BlendMode.clear);
}

/// Piccola matrice 4×4 (per non dipendere da altre librerie).
class Matrix4Lite {
  final Float64List values;
  Matrix4Lite._(this.values);
  factory Matrix4Lite.translation(double x, double y) =>
      Matrix4Lite._(Float64List.fromList([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, x, y, 0, 1]));

  void _mul(List<double> b) {
    final a = Float64List.fromList(values);
    for (var col = 0; col < 4; col++) {
      for (var row = 0; row < 4; row++) {
        var s = 0.0;
        for (var k = 0; k < 4; k++) {
          s += a[k * 4 + row] * b[col * 4 + k];
        }
        values[col * 4 + row] = s;
      }
    }
  }

  void translate(double x, double y) => _mul([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, x, y, 0, 1]);
  void scale(double x, double y) => _mul([x, 0, 0, 0, 0, y, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]);
  void rotate(double a) {
    final c = math.cos(a), s = math.sin(a);
    _mul([c, s, 0, 0, -s, c, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]);
  }
}
