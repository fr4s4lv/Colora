import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Illustrazioni degli strumenti (disegnate in vettoriale), con la punta
/// colorata del colore in uso: matita, penna, pennarello, pennello, spray,
/// gomma, secchiello, contagocce, spirografo.
enum ToolGlyph { pencil, pen, marker, brush, spray, eraser, bucket, picker, spiro }

class ToolGlyphPainter extends CustomPainter {
  final ToolGlyph glyph;
  final Color color;
  final bool selected;
  ToolGlyphPainter(this.glyph, this.color, {this.selected = false});

  @override
  void paint(Canvas canvas, Size size) {
    // Area di lavoro normalizzata 100×100, strumento disteso in diagonale.
    final s = math.min(size.width, size.height) / 100;
    canvas.save();
    canvas.translate((size.width - 100 * s) / 2, (size.height - 100 * s) / 2);
    canvas.scale(s);
    switch (glyph) {
      case ToolGlyph.pencil:
        _diag(canvas, _pencil);
        break;
      case ToolGlyph.pen:
        _diag(canvas, _pen);
        break;
      case ToolGlyph.marker:
        _diag(canvas, _marker);
        break;
      case ToolGlyph.brush:
        _diag(canvas, _brush);
        break;
      case ToolGlyph.spray:
        _spray(canvas);
        break;
      case ToolGlyph.eraser:
        _diag(canvas, _eraser);
        break;
      case ToolGlyph.bucket:
        _bucket(canvas);
        break;
      case ToolGlyph.picker:
        _diag(canvas, _picker);
        break;
      case ToolGlyph.spiro:
        _spiro(canvas);
        break;
    }
    canvas.restore();
  }

  /// Disegna lo strumento orizzontale (punta a destra) ruotato di 45°.
  void _diag(Canvas c, void Function(Canvas) draw) {
    c.save();
    c.translate(50, 50);
    c.rotate(-math.pi / 4);
    c.translate(-50, -50);
    // ombra morbida
    c.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(8, 56, 84, 8), const Radius.circular(4)),
      Paint()
        ..color = const Color(0x55000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    draw(c);
    c.restore();
  }

  Shader _cyl(Rect r, Color base) {
    final hsl = HSLColor.fromColor(base);
    Color l(double d) => hsl.withLightness((hsl.lightness + d).clamp(0.0, 1.0)).toColor();
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [l(0.18), l(0.06), base, l(-0.12), l(-0.22)],
      stops: const [0, 0.25, 0.5, 0.8, 1],
    ).createShader(r);
  }

  Paint _fill(Rect r, Color base) => Paint()..shader = _cyl(r, base);

  Color get _tip => color;

  void _pencil(Canvas c) {
    const body = Rect.fromLTWH(14, 42, 54, 16);
    c.drawRect(body, _fill(body, _tip));
    // facce dell'esagono
    final edge = Paint()
      ..color = const Color(0x33000000)
      ..strokeWidth = 0.8;
    c.drawLine(const Offset(14, 47), const Offset(68, 47), edge);
    c.drawLine(const Offset(14, 53), const Offset(68, 53), edge);
    // gommino e ghiera
    const fer = Rect.fromLTWH(8, 41.5, 8, 17);
    c.drawRect(fer, _fill(fer, const Color(0xFFB8B8B8)));
    const rub = Rect.fromLTWH(2, 42.5, 7, 15);
    c.drawRRect(RRect.fromRectAndCorners(rub, topLeft: const Radius.circular(3), bottomLeft: const Radius.circular(3)),
        _fill(rub, const Color(0xFFF08A9A)));
    // legno temperato
    final wood = Path()
      ..moveTo(68, 42)
      ..lineTo(86, 49)
      ..lineTo(86, 51)
      ..lineTo(68, 58)
      ..close();
    c.drawPath(wood, _fill(const Rect.fromLTWH(68, 42, 18, 16), const Color(0xFFE9C9A0)));
    final lead = Path()
      ..moveTo(80, 46.8)
      ..lineTo(94, 50)
      ..lineTo(80, 53.2)
      ..close();
    c.drawPath(lead, _fill(const Rect.fromLTWH(80, 46, 14, 8), _tip));
  }

  void _pen(Canvas c) {
    const body = Rect.fromLTWH(6, 44, 62, 12);
    c.drawRRect(RRect.fromRectAndRadius(body, const Radius.circular(6)), _fill(body, const Color(0xFF2F3340)));
    // fermaglio
    const clip = Rect.fromLTWH(12, 40, 26, 4);
    c.drawRRect(RRect.fromRectAndRadius(clip, const Radius.circular(2)), _fill(clip, const Color(0xFFC9CED6)));
    // anello colorato
    const ring = Rect.fromLTWH(60, 44, 6, 12);
    c.drawRect(ring, _fill(ring, _tip));
    final grip = Path()
      ..moveTo(66, 44.5)
      ..lineTo(84, 48)
      ..lineTo(84, 52)
      ..lineTo(66, 55.5)
      ..close();
    c.drawPath(grip, _fill(const Rect.fromLTWH(66, 44, 18, 12), const Color(0xFFD4D8DE)));
    c.drawCircle(const Offset(88, 50), 2.6, Paint()..color = _tip);
    c.drawLine(const Offset(84, 50), const Offset(88, 50), Paint()
      ..color = const Color(0xFF888C94)
      ..strokeWidth = 2);
  }

  void _marker(Canvas c) {
    const body = Rect.fromLTWH(6, 39, 58, 22);
    c.drawRRect(RRect.fromRectAndRadius(body, const Radius.circular(7)), _fill(body, const Color(0xFFEDEDED)));
    const band = Rect.fromLTWH(14, 39, 10, 22);
    c.drawRect(band, _fill(band, _tip));
    const cap = Rect.fromLTWH(62, 41, 10, 18);
    c.drawRRect(RRect.fromRectAndRadius(cap, const Radius.circular(3)), _fill(cap, const Color(0xFFBDBDBD)));
    final nib = Path()
      ..moveTo(72, 44)
      ..lineTo(88, 46)
      ..lineTo(90, 52)
      ..lineTo(72, 56)
      ..close();
    c.drawPath(nib, _fill(const Rect.fromLTWH(72, 44, 18, 12), _tip));
  }

  void _brush(Canvas c) {
    final handle = Path()
      ..moveTo(2, 47.5)
      ..quadraticBezierTo(30, 45, 56, 44)
      ..lineTo(56, 56)
      ..quadraticBezierTo(30, 55, 2, 52.5)
      ..close();
    c.drawPath(handle, _fill(const Rect.fromLTWH(2, 44, 54, 12), const Color(0xFFB5452B)));
    const fer = Rect.fromLTWH(56, 43, 14, 14);
    c.drawRect(fer, _fill(fer, const Color(0xFFC9CCD2)));
    final hair = Path()
      ..moveTo(70, 43.5)
      ..quadraticBezierTo(84, 42, 96, 50)
      ..quadraticBezierTo(84, 58, 70, 56.5)
      ..close();
    c.drawPath(hair, _fill(const Rect.fromLTWH(70, 42, 26, 16), const Color(0xFF8A6A48)));
    final tip = Path()
      ..moveTo(82, 45)
      ..quadraticBezierTo(90, 46.5, 96, 50)
      ..quadraticBezierTo(90, 53.5, 82, 55)
      ..quadraticBezierTo(85, 50, 82, 45)
      ..close();
    c.drawPath(tip, _fill(const Rect.fromLTWH(82, 45, 14, 10), _tip));
  }

  void _eraser(Canvas c) {
    const sleeve = Rect.fromLTWH(10, 38, 44, 24);
    const rub = Rect.fromLTWH(48, 39, 40, 22);
    c.drawRRect(RRect.fromRectAndRadius(rub, const Radius.circular(5)), _fill(rub, const Color(0xFFF3F1EC)));
    c.drawRRect(RRect.fromRectAndRadius(sleeve, const Radius.circular(4)), _fill(sleeve, const Color(0xFF3D7BD9)));
    c.drawRect(const Rect.fromLTWH(18, 46, 26, 3), Paint()..color = const Color(0x55FFFFFF));
  }

  void _picker(Canvas c) {
    const bulb = Rect.fromLTWH(6, 40, 24, 20);
    c.drawRRect(RRect.fromRectAndRadius(bulb, const Radius.circular(10)), _fill(bulb, const Color(0xFF3A3A40)));
    const collar = Rect.fromLTWH(28, 42, 8, 16);
    c.drawRect(collar, _fill(collar, const Color(0xFFBDBDBD)));
    final glass = Path()
      ..moveTo(36, 44)
      ..lineTo(80, 47)
      ..lineTo(92, 50)
      ..lineTo(80, 53)
      ..lineTo(36, 56)
      ..close();
    c.drawPath(glass, Paint()..color = const Color(0x55DDEEFF));
    final liquid = Path()
      ..moveTo(60, 46)
      ..lineTo(80, 47.6)
      ..lineTo(90, 50)
      ..lineTo(80, 52.4)
      ..lineTo(60, 54)
      ..close();
    c.drawPath(liquid, _fill(const Rect.fromLTWH(60, 46, 30, 8), _tip));
    c.drawPath(
        glass,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0x99FFFFFF));
  }

  void _spray(Canvas c) {
    // bomboletta in piedi con nuvola di colore
    c.drawOval(const Rect.fromLTWH(24, 84, 44, 8), Paint()
      ..color = const Color(0x55000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
    const can = Rect.fromLTWH(26, 36, 38, 52);
    c.drawRRect(RRect.fromRectAndRadius(can, const Radius.circular(6)),
        Paint()..shader = LinearGradient(colors: [
          const Color(0xFF9EA3AB), const Color(0xFFE4E7EB), const Color(0xFF8A8F97)
        ]).createShader(can));
    const label = Rect.fromLTWH(26, 50, 38, 24);
    c.drawRect(label, Paint()..shader = LinearGradient(colors: [
      HSLColor.fromColor(_tip).withLightness((HSLColor.fromColor(_tip).lightness - 0.15).clamp(0.0, 1.0)).toColor(),
      _tip,
      HSLColor.fromColor(_tip).withLightness((HSLColor.fromColor(_tip).lightness - 0.2).clamp(0.0, 1.0)).toColor(),
    ]).createShader(label));
    const capR = Rect.fromLTWH(34, 26, 22, 12);
    c.drawRRect(RRect.fromRectAndRadius(capR, const Radius.circular(4)), _fill(capR, const Color(0xFF2E2E33)));
    c.drawRect(const Rect.fromLTWH(54, 29, 6, 4), Paint()..color = const Color(0xFF1A1A1A));
    final rnd = math.Random(3);
    for (var i = 0; i < 34; i++) {
      final a = -0.6 + rnd.nextDouble() * 0.9;
      final d = 8 + rnd.nextDouble() * 30;
      c.drawCircle(Offset(62 + math.cos(a) * d, 31 + math.sin(a) * d), 0.8 + rnd.nextDouble() * 1.4,
          Paint()..color = _tip.withAlpha(120 + rnd.nextInt(130)));
    }
  }

  void _bucket(Canvas c) {
    c.save();
    c.translate(46, 54);
    c.rotate(-0.45);
    // secchio
    final pail = Path()
      ..moveTo(-24, -20)
      ..lineTo(24, -20)
      ..lineTo(19, 26)
      ..lineTo(-19, 26)
      ..close();
    c.drawPath(pail, _fill(const Rect.fromLTWH(-24, -20, 48, 46), const Color(0xFFB9BEC6)));
    c.drawOval(const Rect.fromLTWH(-24, -25, 48, 10), Paint()..color = const Color(0xFF6C717A));
    c.drawOval(const Rect.fromLTWH(-21, -23.5, 42, 7), Paint()..color = _tip);
    final handle = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = const Color(0xFF8C9199);
    c.drawArc(const Rect.fromLTWH(-24, -44, 48, 48), math.pi, math.pi, false, handle);
    c.restore();
    // colata
    final pour = Path()
      ..moveTo(70, 34)
      ..quadraticBezierTo(84, 40, 82, 62)
      ..quadraticBezierTo(81, 74, 86, 84)
      ..lineTo(78, 84)
      ..quadraticBezierTo(76, 70, 76, 58)
      ..quadraticBezierTo(76, 44, 66, 38)
      ..close();
    c.drawPath(pour, Paint()..color = _tip);
    c.drawOval(const Rect.fromLTWH(66, 82, 30, 8), Paint()..color = _tip);
  }

  void _spiro(Canvas c) {
    void gear(Offset center, double r, int teeth, Color col, {bool ring = false}) {
      final path = Path();
      for (var i = 0; i <= teeth * 2; i++) {
        final a = i * math.pi / teeth;
        final rr = i.isEven ? r : r - 3;
        final p = center + Offset(math.cos(a) * rr, math.sin(a) * rr);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      c.drawPath(path, Paint()..color = col);
    }

    gear(const Offset(50, 50), 44, 36, const Color(0x8C7FA7E8));
    c.drawCircle(const Offset(50, 50), 33, Paint()..color = const Color(0xFF26262B));
    gear(const Offset(62, 50), 19, 14, const Color(0xCCFFB074));
    c.drawCircle(const Offset(66, 44), 2.6, Paint()..color = const Color(0xFF26262B));
    c.drawCircle(const Offset(58, 56), 2.6, Paint()..color = const Color(0xFF26262B));
    // traccia colorata
    final trace = Path();
    for (var i = 0; i <= 200; i++) {
      final t = i / 200 * math.pi * 2 * 3;
      const rr = 13.0, rr2 = 9.0;
      final x = 50 + (rr + rr2) * math.cos(t) * 0.9 + 6 * math.cos(t * 3.3);
      final y = 50 + (rr + rr2) * math.sin(t) * 0.9 - 6 * math.sin(t * 3.3);
      if (i == 0) {
        trace.moveTo(x, y);
      } else {
        trace.lineTo(x, y);
      }
    }
    c.drawPath(
        trace,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = _tip);
  }

  @override
  bool shouldRepaint(covariant ToolGlyphPainter old) =>
      old.glyph != glyph || old.color != color || old.selected != selected;
}

class ToolGlyphView extends StatelessWidget {
  final ToolGlyph glyph;
  final Color color;
  final double size;
  const ToolGlyphView({super.key, required this.glyph, required this.color, this.size = 56});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: ToolGlyphPainter(glyph, color));
}
