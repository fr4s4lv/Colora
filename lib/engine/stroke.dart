import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart' show HSLColor;

import 'brushes.dart';
import 'textures.dart';

class StrokePoint {
  final double x, y, p;
  const StrokePoint(this.x, this.y, this.p);
  Offset get o => Offset(x, y);
}

/// Zona del disegno (maschera alfa) entro cui confinare tratti e riempimenti.
class Region {
  final ui.Image mask;
  final Rect rect;
  Region(this.mask, this.rect);
}

class Stroke {
  final BrushPreset brush;
  final Color color;
  final double size;
  final double opacity;
  final int seed;
  final List<StrokePoint> points = [];

  /// Modalità guidata: maschera della zona (null = nessun limite).
  Region? clip;
  Future<Region?>? clipFuture;
  bool clipPending = false;

  /// In modalità guidata, tratto iniziato fuori da ogni zona: non disegna nulla.
  bool blocked = false;

  bool _uniform = true;

  Stroke({
    required this.brush,
    required this.color,
    required this.size,
    required this.opacity,
    required this.seed,
  });

  void add(StrokePoint p) {
    if (points.isNotEmpty && (p.p - points.first.p).abs() > 0.02) _uniform = false;
    points.add(p);
  }

  bool get uniformPressure => _uniform;

  Rect bounds() {
    double minX = double.infinity, minY = double.infinity;
    double maxX = -double.infinity, maxY = -double.infinity;
    for (final p in points) {
      if (p.x < minX) minX = p.x;
      if (p.y < minY) minY = p.y;
      if (p.x > maxX) maxX = p.x;
      if (p.y > maxY) maxY = p.y;
    }
    final st = brush.style;
    final k = (st == BrushStyle.neon || st == BrushStyle.soft || st == BrushStyle.watercolor) ? 2.8 : 1.2;
    final pad = size * k + 6;
    return Rect.fromLTRB(minX - pad, minY - pad, maxX + pad, maxY + pad);
  }
}

double _w(Stroke s, double p) {
  final ps = s.brush.pressureSize;
  return math.max(0.5, s.size * (1 - ps + ps * p.clamp(0.0, 1.0)));
}

double _avgP(Stroke s) {
  if (s.points.isEmpty) return 1;
  double t = 0;
  for (final p in s.points) {
    t += p.p;
  }
  return t / s.points.length;
}

Path _smoothPath(List<StrokePoint> pts) {
  final path = Path()..moveTo(pts[0].x, pts[0].y);
  if (pts.length < 3) {
    for (var i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].x, pts[i].y);
    }
    return path;
  }
  for (var i = 1; i < pts.length - 1; i++) {
    final mx = (pts[i].x + pts[i + 1].x) / 2;
    final my = (pts[i].y + pts[i + 1].y) / 2;
    path.quadraticBezierTo(pts[i].x, pts[i].y, mx, my);
  }
  path.lineTo(pts.last.x, pts.last.y);
  return path;
}

/// Disegna un tratto completo sul canvas (coordinate del disegno).
void drawStroke(Canvas canvas, Stroke s, BrushTextures tex) {
  if (s.points.isEmpty || s.clipPending || s.blocked) return;
  final b = s.brush;
  var r = s.bounds();
  final clip = s.clip;
  if (clip != null) {
    r = r.intersect(clip.rect);
    if (r.width <= 0 || r.height <= 0) return;
  }
  final layer = Paint()
    ..color = Color.fromRGBO(0, 0, 0, s.opacity.clamp(0.0, 1.0))
    ..blendMode = b.eraser ? BlendMode.dstOut : b.blend;
  canvas.saveLayer(r, layer);
  canvas.clipRect(r);
  final color = b.eraser ? const Color(0xFF000000) : s.color;
  switch (b.style) {
    case BrushStyle.round:
      _round(canvas, s, color);
      break;
    case BrushStyle.flat:
      _flat(canvas, s, color);
      break;
    case BrushStyle.bristle:
      _bristle(canvas, s, color);
      break;
    case BrushStyle.soft:
      _soft(canvas, s, color);
      break;
    case BrushStyle.spray:
      _spray(canvas, s, color, glitter: false);
      break;
    case BrushStyle.glitter:
      _spray(canvas, s, color, glitter: true);
      break;
    case BrushStyle.watercolor:
      _watercolor(canvas, s, color);
      break;
    case BrushStyle.neon:
      _neon(canvas, s, color);
      break;
  }
  if (b.texture != TextureKind.none) {
    canvas.drawRect(r, tex.maskPaint(b.texture));
  }
  if (clip != null) {
    canvas.drawImage(clip.mask, clip.rect.topLeft, Paint()..blendMode = BlendMode.dstIn);
  }
  canvas.restore();
}

void _round(Canvas c, Stroke s, Color color, {double widthMul = 1}) {
  final pts = s.points;
  if (pts.length == 1) {
    c.drawCircle(pts.first.o, _w(s, pts.first.p) * widthMul / 2, Paint()..color = color);
    return;
  }
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  if (s.uniformPressure || s.brush.pressureSize == 0) {
    paint.strokeWidth = _w(s, pts.first.p) * widthMul;
    c.drawPath(_smoothPath(pts), paint);
    return;
  }
  for (var i = 1; i < pts.length; i++) {
    final a = pts[i - 1], b = pts[i];
    paint.strokeWidth = _w(s, (a.p + b.p) / 2) * widthMul;
    c.drawLine(a.o, b.o, paint);
  }
}

void _flat(Canvas c, Stroke s, Color color) {
  final ang = s.brush.angle * math.pi / 180;
  final nx = math.cos(ang), ny = math.sin(ang);
  final fill = Paint()
    ..color = color
    ..style = PaintingStyle.fill;
  final pts = s.points;
  if (pts.length == 1) {
    final p = pts.first;
    final w = _w(s, p.p) / 2;
    c.drawLine(
      Offset(p.x + nx * w, p.y + ny * w),
      Offset(p.x - nx * w, p.y - ny * w),
      Paint()
        ..color = color
        ..strokeWidth = math.max(1.0, s.size * 0.18)
        ..strokeCap = StrokeCap.round,
    );
    return;
  }
  for (var i = 1; i < pts.length; i++) {
    final a = pts[i - 1], b = pts[i];
    final wa = _w(s, a.p) / 2, wb = _w(s, b.p) / 2;
    final path = Path()
      ..moveTo(a.x + nx * wa, a.y + ny * wa)
      ..lineTo(b.x + nx * wb, b.y + ny * wb)
      ..lineTo(b.x - nx * wb, b.y - ny * wb)
      ..lineTo(a.x - nx * wa, a.y - ny * wa)
      ..close();
    c.drawPath(path, fill);
  }
  // Filo sottile che evita interruzioni quando si muove lungo la punta.
  _round(c, s, color, widthMul: 0.18);
}

List<Offset> _normals(List<StrokePoint> pts) {
  final n = List<Offset>.filled(pts.length, const Offset(0, 1));
  for (var i = 0; i < pts.length; i++) {
    final a = pts[math.max(0, i - 2)];
    final b = pts[math.min(pts.length - 1, i + 2)];
    final dx = b.x - a.x, dy = b.y - a.y;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len > 0.001) {
      n[i] = Offset(-dy / len, dx / len);
    } else if (i > 0) {
      n[i] = n[i - 1];
    }
  }
  return n;
}

void _bristle(Canvas c, Stroke s, Color color) {
  final pts = s.points;
  if (pts.length < 2) {
    _round(c, s, color);
    return;
  }
  final count = (s.size / 2.2).clamp(6, 26).round();
  final rnd = math.Random(s.seed);
  final normals = _normals(pts);
  final avg = _w(s, _avgP(s));
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  // Corpo pieno al centro per evitare un effetto "rastrello".
  paint
    ..color = color
    ..strokeWidth = avg * 0.55;
  c.drawPath(_smoothPath(pts), paint);
  for (var j = 0; j < count; j++) {
    final off = (j / (count - 1) - 0.5) + (rnd.nextDouble() - 0.5) * 0.08;
    final alpha = 0.5 + rnd.nextDouble() * 0.5;
    final light = rnd.nextDouble() < 0.25;
    final hsl = HSLColor.fromColor(color);
    final varied = hsl
        .withLightness((hsl.lightness + (light ? 0.08 : -0.06) * rnd.nextDouble()).clamp(0.0, 1.0))
        .toColor();
    final path = Path();
    for (var i = 0; i < pts.length; i++) {
      final w = _w(s, pts[i].p);
      final p = pts[i].o + normals[i] * (off * w);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    paint
      ..color = varied.withAlpha((alpha * 255).round())
      ..strokeWidth = math.max(0.8, avg / count * (1.2 + rnd.nextDouble() * 1.4));
    c.drawPath(path, paint);
  }
}

void _soft(Canvas c, Stroke s, Color color) {
  final pts = s.points;
  final w = _w(s, _avgP(s));
  final blur = MaskFilter.blur(BlurStyle.normal, math.max(0.5, w * 0.28));
  if (pts.length == 1) {
    c.drawCircle(pts.first.o, w * 0.3, Paint()
      ..color = color
      ..maskFilter = blur);
    return;
  }
  c.drawPath(
    _smoothPath(pts),
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = w * 0.55
      ..maskFilter = blur,
  );
}

void _watercolor(Canvas c, Stroke s, Color color) {
  final pts = s.points;
  final w = _w(s, _avgP(s));
  final blur = MaskFilter.blur(BlurStyle.normal, math.max(0.5, w * 0.10));
  if (pts.length == 1) {
    c.drawCircle(pts.first.o, w / 2, Paint()
      ..color = color
      ..maskFilter = blur);
    return;
  }
  final path = _smoothPath(pts);
  c.drawPath(
    path,
    Paint()
      ..color = color.withAlpha(200)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = w
      ..maskFilter = blur,
  );
  // Bordo leggermente più carico, tipico dell'acquerello.
  final hsl = HSLColor.fromColor(color);
  final edge = hsl.withLightness((hsl.lightness - 0.12).clamp(0.0, 1.0)).toColor();
  c.drawPath(
    path,
    Paint()
      ..color = edge.withAlpha(90)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = w * 1.02
      ..maskFilter = MaskFilter.blur(BlurStyle.outer, math.max(0.5, w * 0.04)),
  );
}

void _neon(Canvas c, Stroke s, Color color) {
  final pts = s.points;
  final w = _w(s, _avgP(s));
  final core = Color.lerp(color, const Color(0xFFFFFFFF), 0.7)!;
  if (pts.length == 1) {
    c.drawCircle(pts.first.o, w, Paint()
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.6));
    c.drawCircle(pts.first.o, w * 0.25, Paint()..color = core);
    return;
  }
  final path = _smoothPath(pts);
  final base = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  c.drawPath(
      path,
      base
        ..color = color
        ..strokeWidth = w * 1.8
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.7));
  c.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color
        ..strokeWidth = w * 0.8);
  c.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = core
        ..strokeWidth = w * 0.35);
}

void _spray(Canvas c, Stroke s, Color color, {required bool glitter}) {
  final pts = s.points;
  final rnd = math.Random(s.seed);
  final spacing = math.max(1.5, s.size * 0.12);
  final dot = math.max(0.8, s.size * (glitter ? 0.06 : 0.025));
  final perDab = (s.size * (glitter ? 0.35 : 0.8)).clamp(5, 60).round();
  final main = <Offset>[];
  final light = <Offset>[];
  final dark = <Offset>[];
  final sparkle = <Offset>[];

  void dab(Offset center, double w) {
    for (var k = 0; k < perDab; k++) {
      final a = rnd.nextDouble() * math.pi * 2;
      final rr = math.sqrt(rnd.nextDouble()) * w / 2;
      final p = center + Offset(math.cos(a) * rr, math.sin(a) * rr);
      if (!glitter) {
        main.add(p);
      } else {
        final t = rnd.nextDouble();
        if (t < 0.4) {
          main.add(p);
        } else if (t < 0.7) {
          light.add(p);
        } else if (t < 0.92) {
          dark.add(p);
        } else {
          sparkle.add(p);
        }
      }
    }
  }

  dab(pts.first.o, _w(s, pts.first.p));
  double carry = 0;
  for (var i = 1; i < pts.length; i++) {
    final a = pts[i - 1], b = pts[i];
    final seg = (b.o - a.o).distance;
    var d = spacing - carry;
    while (d <= seg) {
      final t = d / seg;
      dab(Offset.lerp(a.o, b.o, t)!, _w(s, a.p + (b.p - a.p) * t));
      d += spacing;
    }
    carry = seg - (d - spacing);
  }

  final paint = Paint()
    ..strokeCap = StrokeCap.round
    ..strokeWidth = dot;
  c.drawPoints(ui.PointMode.points, main, paint..color = color);
  if (glitter) {
    final hsl = HSLColor.fromColor(color);
    c.drawPoints(ui.PointMode.points, light,
        paint..color = hsl.withLightness((hsl.lightness + 0.25).clamp(0.0, 1.0)).toColor());
    c.drawPoints(ui.PointMode.points, dark,
        paint..color = hsl.withLightness((hsl.lightness - 0.2).clamp(0.0, 1.0)).toColor());
    c.drawPoints(ui.PointMode.points, sparkle,
        paint
          ..color = const Color(0xFFFFFFFF)
          ..strokeWidth = dot * 1.3);
  }
}

// ---------------------------------------------------------------------------
// Operazioni di pittura (applicate al livello colore)

enum FillStyle { solid, texture, gradient }

abstract class PaintOp {
  Future<void> get ready;
  bool get isNoop;
  void paint(Canvas c, BrushTextures tex);
}

class StrokeOp implements PaintOp {
  final Stroke stroke;
  StrokeOp(this.stroke);

  @override
  Future<void> get ready => stroke.clipFuture ?? Future<void>.value();

  @override
  bool get isNoop => stroke.blocked || stroke.points.isEmpty;

  @override
  void paint(Canvas c, BrushTextures tex) => drawStroke(c, stroke, tex);
}

class FillOp implements PaintOp {
  final Region region;
  final Color color;
  final double opacity;
  final FillStyle style;
  final TextureKind texture;
  final Offset origin;
  final BlendMode blend;

  FillOp({
    required this.region,
    required this.color,
    required this.opacity,
    required this.style,
    required this.texture,
    required this.origin,
    this.blend = BlendMode.srcOver,
  });

  @override
  Future<void> get ready => Future<void>.value();

  @override
  bool get isNoop => false;

  @override
  void paint(Canvas c, BrushTextures tex) {
    final r = region.rect;
    c.saveLayer(
        r,
        Paint()
          ..color = Color.fromRGBO(0, 0, 0, opacity.clamp(0.0, 1.0))
          ..blendMode = blend);
    if (style == FillStyle.gradient) {
      final hsl = HSLColor.fromColor(color);
      final light = hsl.withLightness((hsl.lightness + 0.28).clamp(0.0, 1.0)).toColor();
      final dark = hsl.withLightness((hsl.lightness - 0.18).clamp(0.0, 1.0)).toColor();
      double radius = 1;
      for (final corner in [r.topLeft, r.topRight, r.bottomLeft, r.bottomRight]) {
        radius = math.max(radius, (corner - origin).distance);
      }
      c.drawRect(
          r,
          Paint()
            ..shader = ui.Gradient.radial(origin, radius, [light, color, dark], [0.0, 0.5, 1.0]));
    } else {
      c.drawRect(r, Paint()..color = color);
      if (style == FillStyle.texture) {
        final k = texture == TextureKind.none ? TextureKind.crayon : texture;
        c.drawRect(r, tex.maskPaint(k));
      }
    }
    c.drawImage(region.mask, r.topLeft, Paint()..blendMode = BlendMode.dstIn);
    c.restore();
  }
}

class ClearOp implements PaintOp {
  @override
  Future<void> get ready => Future<void>.value();

  @override
  bool get isNoop => false;

  @override
  void paint(Canvas c, BrushTextures tex) {
    c.drawPaint(Paint()..blendMode = BlendMode.clear);
  }
}
