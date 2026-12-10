import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'stroke.dart';
import 'textures.dart';

/// Disegno simmetrico: ogni tratto viene ripetuto specchiato o ruotato.
enum SymmetryMode {
  nessuna('Nessuna'),
  verticale('Specchio verticale'),
  orizzontale('Specchio orizzontale'),
  quattro('Quattro quadranti'),
  mandala('Mandala');

  final String label;
  const SymmetryMode(this.label);
}

Float64List _m(double a, double b, double c, double d, double tx, double ty) =>
    Float64List.fromList([a, b, 0, 0, c, d, 0, 0, 0, 0, 1, 0, tx, ty, 0, 1]);

/// Trasformazioni (la prima è sempre l'identità) attorno al centro [o].
/// [spicchi]: numero di ripetizioni del mandala; [specchio]: ogni spicchio è anche riflesso (caleidoscopio).
List<Float64List> symmetryTransforms(SymmetryMode mode, Offset o, {int spicchi = 8, bool specchio = false}) {
  final cx = o.dx, cy = o.dy;
  final id = _m(1, 0, 0, 1, 0, 0);
  final flipX = _m(-1, 0, 0, 1, 2 * cx, 0); // specchio sull'asse verticale
  final flipY = _m(1, 0, 0, -1, 0, 2 * cy); // specchio sull'asse orizzontale
  final both = _m(-1, 0, 0, -1, 2 * cx, 2 * cy);
  switch (mode) {
    case SymmetryMode.nessuna:
      return [id];
    case SymmetryMode.verticale:
      return [id, flipX];
    case SymmetryMode.orizzontale:
      return [id, flipY];
    case SymmetryMode.quattro:
      return [id, flipX, flipY, both];
    case SymmetryMode.mandala:
      final out = <Float64List>[];
      for (var k = 0; k < spicchi; k++) {
        final a = k * 2 * math.pi / spicchi;
        final co = math.cos(a), si = math.sin(a);
        // rotazione attorno al centro
        out.add(_m(co, si, -si, co, cx - co * cx + si * cy, cy - si * cx - co * cy));
        if (specchio) {
          // riflessione sull'asse dello spicchio: rotazione · specchio verticale
          out.add(_m(-co, -si, -si, co, cx + co * cx + si * cy, cy + si * cx - co * cy));
        }
      }
      return out;
  }
}

/// Assi da mostrare sul foglio come guida.
List<(Offset, Offset)> symmetryAxes(SymmetryMode mode, Rect r, {int spicchi = 8}) {
  final c = r.center;
  final big = r.longestSide;
  switch (mode) {
    case SymmetryMode.nessuna:
      return const [];
    case SymmetryMode.verticale:
      return [(Offset(c.dx, r.top), Offset(c.dx, r.bottom))];
    case SymmetryMode.orizzontale:
      return [(Offset(r.left, c.dy), Offset(r.right, c.dy))];
    case SymmetryMode.quattro:
      return [(Offset(c.dx, r.top), Offset(c.dx, r.bottom)), (Offset(r.left, c.dy), Offset(r.right, c.dy))];
    case SymmetryMode.mandala:
      return [
        for (var k = 0; k < spicchi; k++)
          (c, c + Offset(math.sin(k * 2 * math.pi / spicchi), -math.cos(k * 2 * math.pi / spicchi)) * big),
      ];
  }
}

/// Un'operazione ripetuta con tutte le trasformazioni della simmetria.
class SymmetricOp extends PaintOp {
  final PaintOp inner;
  final List<Float64List> transforms;
  SymmetricOp(this.inner, this.transforms);

  @override
  Future<void> get ready => inner.ready;

  @override
  bool get isNoop => inner.isNoop;

  @override
  void paint(Canvas c, BrushTextures tex) {
    for (final t in transforms) {
      c.save();
      c.transform(t);
      inner.paint(c, tex);
      c.restore();
    }
  }

  @override
  void dispose() => inner.dispose();
}
