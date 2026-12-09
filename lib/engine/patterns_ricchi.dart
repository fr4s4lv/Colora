part of 'patterns.dart';

// Motivi ricchi: fogliame barocco, damasco a rete e con perle, cuori e patchwork
// tirolesi ricamati, fiori di Natale ad acquerello, stelle di Natale a losanghe,
// renne e bastoncini, bosco di Natale.

const _red = Color(0xFFC8102E);
const _green = Color(0xFF2F6B3A);

// ------------------------------------------------------------- texture

/// Fondo di tela: piccole fibre orizzontali e verticali.
void _linen(Canvas c, double w, double h, Color base, int seed, {double amount = 1}) {
  _bg(c, w, h, base);
  final rnd = math.Random(seed);
  final n = (w * h / 30 * amount).round();
  for (var i = 0; i < n; i++) {
    final o = Offset(rnd.nextDouble() * w, rnd.nextDouble() * h);
    final col = _shade(base, (rnd.nextDouble() - 0.5) * 0.16).withAlpha(110);
    final l = 2 + rnd.nextDouble() * 5;
    c.drawLine(o, o + (rnd.nextBool() ? Offset(l, 0) : Offset(0, l)), _stroke(Paint()..color = col, 0.9));
  }
}

/// Ombra morbida «ad acquerello» sotto una forma.
Paint _wash(Color col, {double blur = 1.2}) => Paint()
  ..color = col
  ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);

Paint _grad(Offset a, Offset b, List<Color> cols) =>
    Paint()..shader = ui.Gradient.linear(a, b, cols, [for (var i = 0; i < cols.length; i++) i / (cols.length - 1)]);

// ------------------------------------------------------- piccoli soggetti

void _berries(Canvas c, Offset o, int n, double r, math.Random rnd) {
  final stem = _stroke(Paint()..color = const Color(0xFF7A5A3A), r * 0.18);
  for (var i = 0; i < n; i++) {
    final a = rnd.nextDouble() * math.pi * 2;
    final d = r * (0.6 + rnd.nextDouble() * 2.2);
    final b = o + Offset(math.cos(a), math.sin(a)) * d;
    c.drawLine(o, b, stem);
    c.drawCircle(b, r, Paint()..shader = ui.Gradient.radial(b - Offset(r * 0.35, r * 0.35), r * 1.3, const [Color(0xFFFF5A5A), Color(0xFFC41E2A), Color(0xFF7A0E16)], [0, 0.55, 1]));
    c.drawCircle(b - Offset(r * 0.35, r * 0.35), r * 0.25, Paint()..color = const Color(0xCCFFFFFF));
  }
}

void _holly(Canvas c, Offset o, double len, double ang, {bool berries = true, math.Random? rnd}) {
  for (final da in [-0.5, 0.45]) {
    final a = ang + da;
    final leaf = _hollyLeaf(o, len, a);
    final tip = o + Offset(math.cos(a), math.sin(a)) * len;
    c.drawPath(leaf, _grad(o, tip, const [Color(0xFF1F5A2E), Color(0xFF3E8E4A)]));
    c.drawLine(o, tip, _stroke(Paint()..color = const Color(0xFF8BC48A), len * 0.03));
  }
  if (berries) _berries(c, o, 3, len * 0.14, rnd ?? math.Random(1));
}

void _poinsettia(Canvas c, Offset o, double r, double rot) {
  void bracts(double rr, double off, List<Color> cols) {
    for (var i = 0; i < 6; i++) {
      final a = rot + off + i * math.pi / 3;
      final tip = o + Offset(math.cos(a), math.sin(a)) * rr;
      c.drawPath(_leafPath(o, tip, rr * 0.3), _grad(o, tip, cols));
      c.drawLine(o, tip - (tip - o) * 0.1, _stroke(Paint()..color = const Color(0x55600000), rr * 0.025));
    }
  }

  for (var i = 0; i < 4; i++) {
    final a = rot + 0.6 + i * math.pi / 2;
    final tip = o + Offset(math.cos(a), math.sin(a)) * r * 1.15;
    c.drawPath(_leafPath(o, tip, r * 0.3), _grad(o, tip, const [Color(0xFF2E6B35), Color(0xFF4E8F4A)]));
  }
  bracts(r, 0, const [Color(0xFF8E0F1C), Color(0xFFD7263D), Color(0xFFE8505B)]);
  bracts(r * 0.7, math.pi / 6, const [Color(0xFF9E1222), Color(0xFFE2343F)]);
  for (var i = 0; i < 7; i++) {
    final a = i / 7 * math.pi * 2;
    c.drawCircle(o + Offset(math.cos(a), math.sin(a)) * r * 0.08, r * 0.05,
        Paint()..color = i.isEven ? const Color(0xFFE5C23A) : const Color(0xFF7DA43A));
  }
}

void _rose(Canvas c, Offset o, double r, Color col) {
  final light = _shade(col, 0.14), dark = _shade(col, -0.22);
  for (var i = 0; i < 3; i++) {
    final a = i * 2.1 + 0.4;
    final tip = o + Offset(math.cos(a), math.sin(a)) * r * 1.35;
    c.drawPath(_leafPath(o, tip, r * 0.32), _grad(o, tip, const [Color(0xFF3E6B3F), Color(0xFF6E9A5E)]));
  }
  // petali esterni, poi sempre più chiusi verso il centro
  for (var ring = 0; ring < 3; ring++) {
    final n = 7 - ring * 2;
    final rr = r * (1 - ring * 0.28);
    for (var i = 0; i < n; i++) {
      final a = i / n * math.pi * 2 + ring * 0.5;
      final cen = o + Offset(math.cos(a), math.sin(a)) * rr * 0.45;
      final pr = rr * 0.55;
      c.drawCircle(cen, pr, Paint()
        ..shader = ui.Gradient.radial(cen + Offset(math.cos(a), math.sin(a)) * pr * 0.5, pr * 1.2, [light, col, dark], [0, 0.55, 1]));
      c.drawArc(Rect.fromCircle(center: cen, radius: pr), a - 1.2, 2.4, false, _stroke(Paint()..color = _shade(col, 0.22).withAlpha(200), r * 0.025));
    }
  }
  c.drawCircle(o, r * 0.22, Paint()..color = dark);
  c.drawArc(Rect.fromCircle(center: o, radius: r * 0.14), 0.5, 4.2, false, _stroke(Paint()..color = _shade(col, -0.35), r * 0.04));
  c.drawArc(Rect.fromCircle(center: o + Offset(r * 0.03, 0), radius: r * 0.07), 2.5, 3.5, false, _stroke(Paint()..color = _shade(col, -0.35), r * 0.035));
}

void _peony(Canvas c, Offset o, double r, math.Random rnd) {
  const cream = [Color(0xFFFFF6E3), Color(0xFFF7E7C6), Color(0xFFF1D9B0)];
  for (var layer = 0; layer < 3; layer++) {
    final n = 7 - layer;
    final rr = r * (1 - layer * 0.25);
    for (var i = 0; i < n; i++) {
      final a = i / n * math.pi * 2 + layer * 0.4;
      final cen = o + Offset(math.cos(a), math.sin(a)) * rr * 0.55;
      c.drawCircle(cen, rr * 0.48, Paint()..shader = ui.Gradient.radial(cen, rr * 0.5, [cream[layer], cream[(layer + 1) % 3], const Color(0xFFE8C9A0)], [0, 0.7, 1]));
    }
  }
  for (var i = 0; i < 10; i++) {
    final a = rnd.nextDouble() * math.pi * 2;
    c.drawLine(o, o + Offset(math.cos(a), math.sin(a)) * r * 0.25, _stroke(Paint()..color = const Color(0xFFE0533D), r * 0.03));
  }
  c.drawCircle(o, r * 0.08, Paint()..color = const Color(0xFFE7A23A));
}

void _bow(Canvas c, Offset o, double s, Color col) {
  final dark = _shade(col, -0.15);
  for (final sx in [-1.0, 1.0]) {
    c.save();
    c.translate(o.dx, o.dy);
    c.scale(sx, 1);
    c.drawPath(
        Path()
          ..moveTo(0, 0)
          ..cubicTo(s * 0.4, -s * 0.75, s * 1.15, -s * 0.55, s * 0.95, -s * 0.05)
          ..cubicTo(s * 0.85, s * 0.3, s * 0.4, s * 0.15, 0, 0)
          ..close(),
        _grad(Offset.zero, Offset(s, 0), [dark, col, _shade(col, 0.1)]));
    c.drawPath(
        Path()
          ..moveTo(s * 0.05, s * 0.05)
          ..cubicTo(s * 0.25, s * 0.5, s * 0.4, s * 0.8, s * 0.55, s * 1.05)
          ..lineTo(s * 0.32, s * 0.95)
          ..cubicTo(s * 0.2, s * 0.65, s * 0.08, s * 0.4, -s * 0.02, s * 0.1)
          ..close(),
        Paint()..color = col);
    c.restore();
  }
  c.drawOval(Rect.fromCenter(center: o, width: s * 0.32, height: s * 0.36), Paint()..color = dark);
}

void _blueStar(Canvas c, Offset o, double r) {
  for (var i = 0; i < 6; i++) {
    final a = i * math.pi / 3;
    final tip = o + Offset(math.cos(a), math.sin(a)) * r;
    c.drawPath(_leafPath(o, tip, r * 0.22), _grad(o, tip, const [Color(0xFF8FA9C2), Color(0xFFC9DBEA)]));
  }
  c.drawCircle(o, r * 0.12, Paint()..color = const Color(0xFFD9534F));
}

void _pineSprig(Canvas c, Offset o, double len, double ang) {
  final d = Offset(math.cos(ang), math.sin(ang));
  final n = Offset(-d.dy, d.dx);
  c.drawLine(o, o + d * len, _stroke(Paint()..color = const Color(0xFF5B4632), len * 0.025));
  for (var i = 1; i < 18; i++) {
    final b = o + d * (len * i / 18);
    final l = len * 0.22 * math.sin(i / 18 * math.pi + 0.3);
    final col = i.isEven ? const Color(0xFF2E5E36) : const Color(0xFF3F7A45);
    c.drawLine(b, b + (n + d * 0.6) * l, _stroke(Paint()..color = col, len * 0.018));
    c.drawLine(b, b + (-n + d * 0.6) * l, _stroke(Paint()..color = col, len * 0.018));
  }
}

void _fir(Canvas c, Offset base, double h, Color col, int style, math.Random rnd) {
  c.drawLine(base, base - Offset(0, h * 0.25), _stroke(Paint()..color = const Color(0xFF6B4E32), h * 0.04));
  final top = base - Offset(0, h);
  final light = _shade(col, 0.12), dark = _shade(col, -0.1);
  if (style == 0) {
    // rami spioventi a strati
    for (var k = 0; k < 7; k++) {
      final y = top.dy + h * (0.08 + k * 0.12);
      final wd = h * (0.08 + k * 0.055);
      for (final sx in [-1.0, 1.0]) {
        c.drawPath(
            Path()
              ..moveTo(base.dx, y - h * 0.06)
              ..quadraticBezierTo(base.dx + sx * wd * 0.6, y - h * 0.02, base.dx + sx * wd, y + h * 0.06)
              ..quadraticBezierTo(base.dx + sx * wd * 0.4, y + h * 0.04, base.dx, y + h * 0.04)
              ..close(),
            Paint()..color = k.isEven ? col : dark);
        for (var j = 0; j < 4; j++) {
          final t = 0.25 + j * 0.2;
          c.drawLine(Offset(base.dx + sx * wd * t, y + h * 0.01 * j), Offset(base.dx + sx * wd * (t + 0.12), y + h * (0.04 + 0.01 * j)),
              _stroke(Paint()..color = light.withAlpha(170), h * 0.008));
        }
      }
    }
  } else if (style == 1) {
    // abete a triangoli con ghirlanda di luci
    for (var k = 0; k < 3; k++) {
      final t = top.dy + k * h * 0.22;
      final wd = h * (0.18 + k * 0.08);
      c.drawPath(
          Path()
            ..moveTo(base.dx, t)
            ..lineTo(base.dx + wd, t + h * 0.38)
            ..quadraticBezierTo(base.dx, t + h * 0.43, base.dx - wd, t + h * 0.38)
            ..close(),
          _grad(Offset(base.dx - wd, t), Offset(base.dx + wd, t), [light, col, dark]));
      final g = Path()..moveTo(base.dx - wd * 0.7, t + h * 0.24);
      g.quadraticBezierTo(base.dx, t + h * 0.34, base.dx + wd * 0.7, t + h * 0.24);
      for (var i = 0; i <= 8; i++) {
        final pt = Offset.lerp(Offset(base.dx - wd * 0.7, t + h * 0.24), Offset(base.dx + wd * 0.7, t + h * 0.24), i / 8)! +
            Offset(0, math.sin(i / 8 * math.pi) * h * 0.05);
        c.drawCircle(pt, h * 0.012, Paint()..color = const Color(0xFFFFF1B8));
      }
    }
    c.drawPath(_star(top - Offset(0, h * 0.02), h * 0.05, h * 0.02, 5, -math.pi / 2), Paint()..color = const Color(0xFFF2C94C));
  } else {
    // abete a pennellate di aghi
    c.drawLine(top, base - Offset(0, h * 0.1), _stroke(Paint()..color = const Color(0xFF5B4632), h * 0.015));
    for (var k = 0; k < 16; k++) {
      final t = k / 16;
      final y = top.dy + h * 0.06 + t * h * 0.78;
      final wd = h * (0.05 + t * 0.3);
      for (final sx in [-1.0, 1.0]) {
        c.drawLine(Offset(base.dx, y), Offset(base.dx + sx * wd, y + h * 0.07), _stroke(Paint()..color = rnd.nextBool() ? col : light, h * 0.014));
        c.drawLine(Offset(base.dx + sx * wd * 0.5, y + h * 0.035), Offset(base.dx + sx * wd * 0.62, y + h * 0.075),
            _stroke(Paint()..color = dark, h * 0.008));
      }
    }
  }
}

void _house(Canvas c, Offset o, double s) {
  c.drawOval(Rect.fromCenter(center: o + Offset(0, s * 0.55), width: s * 2.2, height: s * 0.45), Paint()..color = const Color(0xFF203A28));
  final body = Rect.fromCenter(center: o, width: s * 1.3, height: s * 0.95);
  c.drawRect(body, _grad(body.topLeft, body.bottomRight, const [Color(0xFFB8392E), Color(0xFF8E2A22)]));
  c.drawRect(Rect.fromLTWH(body.right - s * 0.35, body.top - s * 0.75, s * 0.16, s * 0.4), Paint()..color = const Color(0xFF7A2A22));
  c.drawPath(
      Path()
        ..moveTo(body.left - s * 0.12, body.top + s * 0.02)
        ..lineTo(o.dx, body.top - s * 0.62)
        ..lineTo(body.right + s * 0.12, body.top + s * 0.02)
        ..close(),
      Paint()..color = const Color(0xFF6E5B3E));
  c.drawLine(Offset(body.left - s * 0.12, body.top + s * 0.02), Offset(o.dx, body.top - s * 0.62), _stroke(Paint()..color = const Color(0xFFEDE6D6), s * 0.06));
  c.drawLine(Offset(o.dx, body.top - s * 0.62), Offset(body.right + s * 0.12, body.top + s * 0.02), _stroke(Paint()..color = const Color(0xFFEDE6D6), s * 0.06));
  for (final dx in [-0.35, 0.35]) {
    final win = Rect.fromCenter(center: o + Offset(dx * s, -s * 0.12), width: s * 0.24, height: s * 0.22);
    c.drawRect(win, Paint()..color = const Color(0xFFF7D774));
    c.drawLine(win.topCenter, win.bottomCenter, _stroke(Paint()..color = const Color(0xFF5A2A20), s * 0.03));
  }
  c.drawRect(Rect.fromCenter(center: o + Offset(0, s * 0.27), width: s * 0.22, height: s * 0.4), Paint()..color = const Color(0xFF6E8A6A));
  final smoke = _stroke(Paint()..color = const Color(0x88D8D8D8), s * 0.08);
  final sx = body.right - s * 0.27, sy = body.top - s * 0.8;
  c.drawPath(
      Path()
        ..moveTo(sx, sy)
        ..cubicTo(sx - s * 0.2, sy - s * 0.2, sx + s * 0.2, sy - s * 0.35, sx, sy - s * 0.55),
      smoke);
}

void _twig(Canvas c, Offset o, double s, Color col, math.Random rnd) {
  final stem = _stroke(Paint()..color = const Color(0xFFB08A5A), s * 0.03);
  c.drawLine(o, o - Offset(0, s), stem);
  for (var i = 0; i < 6; i++) {
    final t = 0.2 + i * 0.13;
    final b = o - Offset(0, s * t);
    final sx = i.isEven ? 1.0 : -1.0;
    final e = b + Offset(sx * s * 0.28, -s * 0.18);
    c.drawLine(b, e, stem);
    c.drawCircle(e, s * 0.045, Paint()..color = col);
    if (rnd.nextBool()) c.drawCircle(Offset.lerp(b, e, 0.55)!, s * 0.03, Paint()..color = col);
  }
  c.drawCircle(o - Offset(0, s), s * 0.05, Paint()..color = col);
}

void _reindeer(Canvas c, Offset o, double s) {
  const fur = Color(0xFF9C6A43), antler = Color(0xFFEAD7B5);
  final ant = _stroke(Paint()..color = antler, s * 0.13);
  for (final sx in [-1.0, 1.0]) {
    final b = o + Offset(sx * s * 0.3, -s * 0.6);
    final t = b + Offset(sx * s * 0.25, -s * 0.75);
    c.drawLine(b, t, ant);
    c.drawLine(Offset.lerp(b, t, 0.45)!, Offset.lerp(b, t, 0.45)! + Offset(sx * s * 0.3, -s * 0.15), ant);
    c.drawLine(Offset.lerp(b, t, 0.75)!, Offset.lerp(b, t, 0.75)! + Offset(-sx * s * 0.12, -s * 0.2), ant);
    c.drawPath(_leafPath(o + Offset(sx * s * 0.45, -s * 0.38), o + Offset(sx * s * 0.95, -s * 0.5), s * 0.15), Paint()..color = fur);
    c.drawPath(_leafPath(o + Offset(sx * s * 0.5, -s * 0.4), o + Offset(sx * s * 0.88, -s * 0.48), s * 0.08), Paint()..color = const Color(0xFFF2B4A8));
  }
  final head = Rect.fromCenter(center: o, width: s * 1.05, height: s * 1.2);
  c.drawOval(head, Paint()..shader = ui.Gradient.radial(o - Offset(s * 0.2, s * 0.25), s * 0.8, [_shade(fur, 0.1), fur, _shade(fur, -0.12)], [0, 0.6, 1]));
  for (final sx in [-1.0, 1.0]) {
    c.drawCircle(o + Offset(sx * s * 0.2, -s * 0.08), s * 0.06, Paint()..color = const Color(0xFF1E1410));
    c.drawCircle(o + Offset(sx * s * 0.2 - s * 0.02, -s * 0.1), s * 0.02, Paint()..color = const Color(0xFFFFFFFF));
    c.drawCircle(o + Offset(sx * s * 0.32, s * 0.15), s * 0.1, _wash(const Color(0x88F28B82), blur: s * 0.04));
  }
  c.drawCircle(o + Offset(0, s * 0.2), s * 0.16, Paint()..shader = ui.Gradient.radial(o + Offset(-s * 0.05, s * 0.14), s * 0.2, const [Color(0xFFFF5252), Color(0xFFB71C1C)]));
  c.drawCircle(o + Offset(-s * 0.05, s * 0.15), s * 0.04, Paint()..color = const Color(0xCCFFFFFF));
  c.drawArc(Rect.fromCircle(center: o + Offset(0, s * 0.3), radius: s * 0.13), 0.5, 2.1, false, _stroke(Paint()..color = const Color(0xFF3A2418), s * 0.03));
}

void _candy(Canvas c, Offset p, double s, double rot) {
  c.save();
  c.translate(p.dx, p.dy);
  c.rotate(rot);
  final cane = Path()
    ..moveTo(0, s)
    ..lineTo(0, -s * 0.35)
    ..arcTo(Rect.fromCircle(center: Offset(s * 0.3, -s * 0.35), radius: s * 0.3), math.pi, math.pi, false)
    ..lineTo(s * 0.6, -s * 0.15);
  c.saveLayer(Rect.fromLTWH(-s * 0.4, -s * 1.1, s * 1.5, s * 2.3), Paint());
  c.drawPath(cane, _stroke(Paint()..color = const Color(0xFFFFFFFF), s * 0.22));
  final stripes = Paint()
    ..color = const Color(0xFFE53935)
    ..blendMode = BlendMode.srcATop;
  for (var k = -6; k < 8; k++) {
    c.drawPath(
        Path()
          ..moveTo(-s * 0.4, k * s * 0.3)
          ..lineTo(s, k * s * 0.3 - s * 0.5)
          ..lineTo(s, k * s * 0.3 - s * 0.38)
          ..lineTo(-s * 0.4, k * s * 0.3 + s * 0.12)
          ..close(),
        stripes);
  }
  c.drawPath(cane, _stroke(Paint()
    ..color = const Color(0x33000000)
    ..blendMode = BlendMode.srcATop, s * 0.05));
  c.restore();
  c.restore();
}

// ------------------------------------------------------- cuori ricamati

/// Cuore tirolese ricamato: bordo a pizzo, cuciture e decoro interno ([kind] 0..5).
void _decoHeart(Canvas c, Offset o, double s, int kind, Color red, Color base) {
  final heart = _heart(o, s);
  final white = Paint()..color = const Color(0xFFF8F4EC);
  // bordo a pizzo: smerlatura lungo il contorno
  final outer = _heart(o + Offset(0, s * 0.02), s * 1.12);
  for (final m in outer.computeMetrics()) {
    for (var d = 0.0; d < m.length; d += s * 0.12) {
      final t = m.getTangentForOffset(d);
      if (t != null) c.drawCircle(t.position, s * 0.065, Paint()..color = kind.isEven ? red : white.color);
    }
  }
  c.drawPath(heart, Paint()..color = kind == 2 ? red : (kind == 4 ? const Color(0xFFDDD2C2) : white.color));
  c.save();
  c.clipPath(heart);
  switch (kind) {
    case 0: // quadretti Vichy
      final g = s * 0.16;
      final half = Paint()..color = red.withAlpha(110);
      for (var x = o.dx - s; x < o.dx + s; x += g) {
        c.drawRect(Rect.fromLTWH(x, o.dy - s, g / 2, s * 2), half);
      }
      for (var y = o.dy - s; y < o.dy + s; y += g) {
        c.drawRect(Rect.fromLTWH(o.dx - s, y, s * 2, g / 2), half);
      }
    case 1: // fiore ricamato
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        c.drawPath(_leafPath(o, o + Offset(math.cos(a), math.sin(a)) * s * 0.32, s * 0.08), Paint()..color = red);
      }
      c.drawCircle(o, s * 0.07, white);
      for (final sx in [-1.0, 1.0]) {
        c.drawPath(_leafPath(o + Offset(0, s * 0.3), o + Offset(sx * s * 0.4, s * 0.12), s * 0.08), Paint()..color = const Color(0xFF6E7D5E));
      }
    case 2: // cuore pieno con cuoricino e puntini
      c.drawPath(_heart(o + Offset(0, s * 0.02), s * 0.45), white);
      c.drawPath(_heart(o + Offset(0, s * 0.02), s * 0.28), Paint()..color = red);
      for (var i = 0; i < 14; i++) {
        final a = i / 14 * math.pi * 2;
        c.drawCircle(o + Offset(math.cos(a) * s * 0.62, math.sin(a) * s * 0.52 - s * 0.1), s * 0.03, white);
      }
    case 3: // pizzo a volute
      final sw = _stroke(Paint()..color = red.withAlpha(160), s * 0.025);
      for (var i = -3; i <= 3; i++) {
        c.drawArc(Rect.fromCircle(center: o + Offset(i * s * 0.25, -s * 0.2), radius: s * 0.13), 0, math.pi * 1.5, false, sw);
        c.drawArc(Rect.fromCircle(center: o + Offset(i * s * 0.25 + s * 0.12, s * 0.12), radius: s * 0.1), math.pi, math.pi * 1.5, false, sw);
      }
    case 4: // stelle alpine
      for (final p in [o + Offset(-s * 0.22, -s * 0.12), o + Offset(s * 0.24, -s * 0.05), o + Offset(0, s * 0.28)]) {
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          c.drawPath(_leafPath(p, p + Offset(math.cos(a), math.sin(a)) * s * 0.15, s * 0.05), white);
        }
        c.drawCircle(p, s * 0.035, Paint()..color = red);
      }
    default: // puntini e cuore centrale
      for (var y = o.dy - s; y < o.dy + s; y += s * 0.14) {
        for (var x = o.dx - s; x < o.dx + s; x += s * 0.14) {
          c.drawCircle(Offset(x, y), s * 0.022, Paint()..color = red.withAlpha(170));
        }
      }
      c.drawPath(_heart(o, s * 0.32), Paint()..color = red);
  }
  c.restore();
  // cucitura
  final inner = _heart(o + Offset(0, s * 0.03), s * 0.86);
  final stitch = Paint()..color = kind == 2 ? white.color : red;
  for (final m in inner.computeMetrics()) {
    for (var d = 0.0; d < m.length; d += s * 0.09) {
      final a = m.getTangentForOffset(d), b = m.getTangentForOffset(math.min(m.length, d + s * 0.045));
      if (a != null && b != null) c.drawLine(a.position, b.position, _stroke(stitch, s * 0.025));
    }
  }
}

// ---------------------------------------------------------------- dati

final List<PatternDef> kRichPatterns = [
  // -------------------------------------------------------- damascati
  PatternDef('fogliame_barocco', 'Fogliame barocco', PatternFamily.damascati, null, size: 280, res: 512, multi: (c, w, h, main) {
    _bg(c, w, h, main);
    final leaf = Paint()..color = _shade(main, 0.17);
    final leaf2 = Paint()..color = _shade(main, 0.11);
    final vein = _stroke(Paint()..color = main, w * 0.004);
    void acanthus(Offset o, double len, double ang) {
      final d = Offset(math.cos(ang), math.sin(ang));
      final n = Offset(-d.dy, d.dx);
      for (var k = 0; k < 5; k++) {
        final t = k / 5;
        final b = o + d * len * t * 0.8;
        final l = len * (0.45 - t * 0.06);
        for (final sx in [1.0, -1.0]) {
          final tip = b + (d * 0.55 + n * sx) * l * 0.7;
          c.drawPath(_leafPath(b, tip, l * 0.26), k.isEven ? leaf : leaf2);
        }
      }
      c.drawPath(_leafPath(o, o + d * len, len * 0.2), leaf);
      c.drawLine(o, o + d * len * 0.95, vein);
      final curl = o + d * len;
      c.drawArc(Rect.fromCircle(center: curl + n * len * 0.08, radius: len * 0.08), ang - math.pi / 2, 4.2, false, _stroke(leaf, len * 0.035));
    }

    final rnd = math.Random(5);
    _wrap2(c, w, h, () {
      for (var k = 0; k < 3; k++) {
        final path = Path();
        final pts = <Offset>[];
        for (var t = 0.0; t <= 1.0001; t += 0.02) {
          final x = t * w;
          final y = k * h / 3 + h / 6 + math.sin(t * math.pi * 2 + k) * h * 0.08 - t * h * 0.15;
          pts.add(Offset(x, y));
        }
        path.addPolygon(pts, false);
        c.drawPath(path, _stroke(leaf, w * 0.008));
        for (var i = 1; i < 7; i++) {
          final p = pts[(i * pts.length / 7).floor()];
          final up = i.isEven ? -1.0 : 1.0;
          acanthus(p, w * (0.17 + rnd.nextDouble() * 0.06), -math.pi / 2 * up + (rnd.nextDouble() - 0.5) * 0.9 - 0.3);
        }
      }
    });
    final tw = _stroke(Paint()..color = const Color(0x10000000), 1);
    for (var i = -40; i < 80; i++) {
      c.drawLine(Offset(i * w / 40, h), Offset(i * w / 40 + h, 0), tw);
    }
  }),
  PatternDef('damasco_perle', 'Damasco con perle', PatternFamily.damascati, null, size: 240, aspect: 1.3, res: 384, multi: (c, w, h, main) {
    _bg(c, w, h, _tint(main, 0.78, sat: 0.25));
    final white = Paint()..color = const Color(0xFFFBFAF5);
    final cut = Paint()..color = _tint(main, 0.78, sat: 0.25);
    _damaskTile(c, w, h, white, cut, w * 0.34);
    _wrap2(c, w, h, () {
      for (final sx in [-1.0, 1.0]) {
        for (var i = 0; i < 11; i++) {
          final t = i / 10;
          final p = Offset(w / 2 + sx * w * (0.36 + 0.06 * math.sin(t * math.pi)), h * 0.12 + t * h * 0.76);
          c.drawCircle(p, w * 0.012, white);
        }
      }
    });
  }),
  PatternDef('damasco_rete', 'Damasco a rete', PatternFamily.damascati, null, size: 200, aspect: 1.4, res: 384, multi: (c, w, h, main) {
    final base = _tint(main, 0.88, sat: 0.35);
    _linen(c, w, h, base, 11, amount: 0.6);
    final ink = Paint()..color = _shade(main, -0.05);
    final cut = Paint()..color = base;
    final line = _stroke(ink, w * 0.012);
    for (final sgn in [1.0, -1.0]) {
      for (var k = -1; k <= 2; k++) {
        final pts = <Offset>[];
        for (var y = 0.0; y <= h; y += 3) {
          pts.add(Offset(k * w / 2 + w / 4 + sgn * w * 0.25 * math.sin(y / h * 2 * math.pi), y));
        }
        c.drawPath(Path()..addPolygon(pts, false), line);
        for (var i = 2; i < pts.length - 2; i += 9) {
          final a = math.atan2(pts[i + 1].dy - pts[i].dy, pts[i + 1].dx - pts[i].dx);
          c.drawPath(_leafPath(pts[i], pts[i] + Offset(math.cos(a + 0.9), math.sin(a + 0.9)) * w * 0.05, w * 0.014), ink);
          c.drawPath(_leafPath(pts[i], pts[i] + Offset(math.cos(a - 0.9), math.sin(a - 0.9)) * w * 0.05, w * 0.014), ink);
        }
      }
    }
    _wrap2(c, w, h, () {
      _damask(c, Offset(w / 4, h / 2), w * 0.14, ink, cut);
      _damask(c, Offset(w * 3 / 4, 0), w * 0.14, ink, cut);
      _damask(c, Offset(w * 3 / 4, h), w * 0.14, ink, cut);
    });
  }),

  // -------------------------------------------------------- tirolesi
  PatternDef('cuori_ricamati', 'Cuori ricamati', PatternFamily.tirolesi, null, size: 260, res: 512, multi: (c, w, h, main) {
    _linen(c, w, h, const Color(0xFFDCD0C0), 21);
    final red = main;
    final rnd = math.Random(31);
    final items = [
      for (var i = 0; i < 9; i++)
        (Offset(((i % 3) + 0.5 + (rnd.nextDouble() - 0.5) * 0.35) * w / 3, ((i ~/ 3) + 0.5 + (rnd.nextDouble() - 0.5) * 0.3) * h / 3),
            w * (0.11 + rnd.nextDouble() * 0.03), (rnd.nextDouble() - 0.5) * 1.0, i % 6),
    ];
    _wrap2(c, w, h, () {
      for (final (o, s, rot, kind) in items) {
        c.save();
        c.translate(o.dx, o.dy);
        c.rotate(rot);
        c.drawPath(_heart(const Offset(3, 4), s * 1.12), _wash(const Color(0x33000000), blur: 3));
        _decoHeart(c, Offset.zero, s, kind, red, const Color(0xFFDCD0C0));
        c.restore();
      }
    });
  }),
  PatternDef('patchwork_tirolese', 'Patchwork tirolese', PatternFamily.tirolesi, null, size: 300, res: 512, multi: (c, w, h, main) {
    final red = main;
    const beige = Color(0xFFD8CBB8);
    final white = Paint()..color = const Color(0xFFF7F2E8);
    void block(Rect r, int kind) {
      c.save();
      c.clipRect(r);
      switch (kind) {
        case 0: // quadretti
          _bg(c, w, h, const Color(0xFFF7F2E8));
          final g = w / 40;
          for (var x = r.left; x < r.right; x += g) {
            c.drawRect(Rect.fromLTWH(x, r.top, g / 2, r.height), Paint()..color = red.withAlpha(120));
          }
          for (var y = r.top; y < r.bottom; y += g) {
            c.drawRect(Rect.fromLTWH(r.left, y, r.width, g / 2), Paint()..color = red.withAlpha(120));
          }
        case 1: // cuore ricamato su rosso
          c.drawRect(r, Paint()..color = red);
          _decoHeart(c, r.center, math.min(r.width, r.height) * 0.3, 4, red, red);
        case 2: // stelle alpine su beige
          c.drawRect(r, Paint()..color = beige);
          for (var y = r.top + r.height * 0.25; y < r.bottom; y += r.height * 0.5) {
            for (var x = r.left + r.width * 0.15; x < r.right; x += r.width * 0.25) {
              _edelweiss(c, Offset(x, y), math.min(r.width, r.height) * 0.12);
            }
          }
        default: // fiorellini bianchi su beige
          c.drawRect(r, Paint()..color = beige);
          for (var y = r.top + 12.0; y < r.bottom; y += 26) {
            for (var x = r.left + 12.0; x < r.right; x += 26) {
              for (var i = 0; i < 3; i++) {
                c.drawPath(_leafPath(Offset(x, y + 4), Offset(x + (i - 1) * 6, y - 5), 2.5), white);
              }
            }
          }
      }
      c.restore();
      // bordo a pizzo
      final lace = _stroke(Paint()..color = const Color(0xFFF7F2E8), 1.6);
      for (var x = r.left; x < r.right; x += 8) {
        c.drawArc(Rect.fromCircle(center: Offset(x + 4, r.top), radius: 4), 0, math.pi, false, lace);
        c.drawArc(Rect.fromCircle(center: Offset(x + 4, r.bottom), radius: 4), math.pi, math.pi, false, lace);
      }
    }

    block(Rect.fromLTWH(0, 0, w * 0.6, h * 0.3), 0);
    block(Rect.fromLTWH(w * 0.6, 0, w * 0.4, h * 0.5), 1);
    block(Rect.fromLTWH(0, h * 0.3, w * 0.35, h * 0.35), 2);
    block(Rect.fromLTWH(w * 0.35, h * 0.3, w * 0.25, h * 0.35), 3);
    block(Rect.fromLTWH(w * 0.6, h * 0.5, w * 0.4, h * 0.5), 0);
    block(Rect.fromLTWH(0, h * 0.65, w * 0.6, h * 0.35), 1);
  }),

  // ---------------------------------------------------------- Natale
  PatternDef('natale_acquerello', 'Fiori di Natale ad acquerello', PatternFamily.natale, null, size: 320, res: 512,
      multi: (c, w, h, main) {
    _bg(c, w, h, _tint(main, 0.95, sat: 0.3));
    final s = w / 512;
    final layout = [
      (Offset(150, 150), 0), (Offset(390, 110), 1), (Offset(330, 330), 2), (Offset(110, 400), 3), (Offset(470, 440), 4),
      (Offset(250, 30), 5), (Offset(40, 250), 5), (Offset(470, 250), 6), (Offset(220, 470), 6), (Offset(30, 60), 7),
    ];
    _wrap2(c, w, h, () {
      for (final (p0, kind) in layout) {
        final p = p0 * s;
        final r = math.Random(kind * 7 + 3);
        switch (kind) {
          case 0:
            _holly(c, p + Offset(40, 40) * s, 60 * s, 0.6, rnd: r);
            _poinsettia(c, p, 70 * s, 0.2);
          case 1:
            _rose(c, p, 58 * s, const Color(0xFFF2A99A));
            _rose(c, p + Offset(60, 10) * s, 44 * s, const Color(0xFFF4B6A6));
          case 2:
            _holly(c, p + Offset(-50, 30) * s, 55 * s, 2.4, rnd: r);
            _peony(c, p, 62 * s, r);
            _berries(c, p + Offset(60, 50) * s, 9, 7 * s, r);
          case 3:
            _peony(c, p, 55 * s, r);
          case 4:
            _poinsettia(c, p, 62 * s, 1.0);
          case 5:
            _bow(c, p, 40 * s, const Color(0xFFEFA9A6));
          case 6:
            _blueStar(c, p, 22 * s);
            _berries(c, p + Offset(-30, 25) * s, 8, 6.5 * s, r);
          default:
            _holly(c, p, 50 * s, 1.2, rnd: r);
        }
      }
    });
  }),
  PatternDef('stelle_losanghe', 'Stelle di Natale a losanghe', PatternFamily.natale, null, size: 300, res: 512,
      multi: (c, w, h, main) {
    _linen(c, w, h, const Color(0xFFEFE7D4), 51, amount: 0.7);
    final cen = [Offset(w / 2, h / 2), Offset.zero, Offset(w, 0), Offset(0, h), Offset(w, h)];
    // riquadri con le stelle di Natale
    for (final o in cen) {
      final dia = Path()
        ..moveTo(o.dx, o.dy - h * 0.3)
        ..lineTo(o.dx + w * 0.3, o.dy)
        ..lineTo(o.dx, o.dy + h * 0.3)
        ..lineTo(o.dx - w * 0.3, o.dy)
        ..close();
      c.drawPath(dia, Paint()..color = const Color(0xFFFAF6EC));
      c.save();
      c.clipPath(dia);
      for (var i = 0; i < 5; i++) {
        _pineSprig(c, o, w * 0.2, i * 1.25 + 0.4);
      }
      _holly(c, o + Offset(w * 0.08, w * 0.06), w * 0.08, 0.8, rnd: math.Random(2));
      _berries(c, o + Offset(-w * 0.1, w * 0.09), 6, w * 0.012, math.Random(3));
      _poinsettia(c, o, w * 0.11, 0.3);
      c.restore();
    }
    // damasco verde nei rombi di fondo
    final sage = Paint()..color = const Color(0xFFA8B48A);
    final cut = Paint()..color = const Color(0xFFEFE7D4);
    for (final o in [Offset(w / 2, 0), Offset(0, h / 2), Offset(w, h / 2), Offset(w / 2, h)]) {
      _damask(c, o, w * 0.12, sage, cut);
      c.drawCircle(o + Offset(0, w * 0.015), w * 0.012, Paint()..color = _red);
    }
    // listelli e rosette dorate
    final rail = _stroke(Paint()..color = const Color(0xFFDCD3BC), w * 0.03);
    final rail2 = _stroke(Paint()..color = const Color(0xFFB9B092), w * 0.006);
    for (final p in [rail, rail2]) {
      for (var k = -1; k <= 1; k++) {
        c.drawLine(Offset(k * w, h / 2), Offset(k * w + w / 2, 0), p);
        c.drawLine(Offset(k * w + w / 2, h), Offset(k * w + w, h / 2), p);
        c.drawLine(Offset(k * w, h / 2), Offset(k * w + w / 2, h), p);
        c.drawLine(Offset(k * w + w / 2, 0), Offset(k * w + w, h / 2), p);
      }
    }
    for (final o in [Offset(w / 2, 0), Offset(0, h / 2), Offset(w, h / 2), Offset(w / 2, h)]) {
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        c.drawPath(_leafPath(o, o + Offset(math.cos(a), math.sin(a)) * w * 0.045, w * 0.012),
            Paint()..color = i.isEven ? const Color(0xFFD4A62A) : _green);
      }
      c.drawCircle(o, w * 0.012, Paint()..color = _red);
    }
  }),
  PatternDef('renne', 'Renne e bastoncini', PatternFamily.natale, null, size: 300, res: 512, multi: (c, w, h, main) {
    _bg(c, w, h, _tint(main, 0.97, sat: 0.2));
    final s = w / 512;
    _wrap2(c, w, h, () {
      _reindeer(c, Offset(140, 160) * s, 88 * s);
      _reindeer(c, Offset(380, 400) * s, 82 * s);
      _candy(c, Offset(370, 120) * s, 78 * s, 0.4);
      _candy(c, Offset(120, 420) * s, 72 * s, -0.3);
      _holly(c, Offset(270, 260) * s, 52 * s, 0.3, rnd: math.Random(5));
      _holly(c, Offset(20, 300) * s, 46 * s, 2.0, rnd: math.Random(6));
      _holly(c, Offset(470, 250) * s, 44 * s, -0.6, rnd: math.Random(7));
      _berries(c, Offset(250, 30) * s, 3, 14 * s, math.Random(8));
    });
  }),
  PatternDef('bosco_natale', 'Bosco di Natale', PatternFamily.natale, null, size: 340, res: 512, multi: (c, w, h, main) {
    final night = _fromHsl(_hsl(main)[0], 0.35, 0.1, 1);
    _bg(c, w, h, night);
    final rnd = math.Random(61);
    for (var i = 0; i < 260; i++) {
      c.drawCircle(Offset(rnd.nextDouble() * w, rnd.nextDouble() * h), 0.6 + rnd.nextDouble() * 1.4, Paint()..color = const Color(0xBBF4F1E6));
    }
    final greens = [const Color(0xFF55795A), const Color(0xFF3F6B4C), const Color(0xFF6E8F6A), const Color(0xFF4A6E62), const Color(0xFF7D9A76)];
    final things = <(Offset, int, double, int)>[];
    for (var row = 0; row < 6; row++) {
      for (var col = 0; col < 6; col++) {
        final p = Offset((col + 0.5 + (row.isOdd ? 0.5 : 0) + (rnd.nextDouble() - 0.5) * 0.3) * w / 6, (row + 0.9) * h / 6);
        final kind = rnd.nextInt(12);
        things.add((p, kind, w * (0.17 + rnd.nextDouble() * 0.08), rnd.nextInt(1 << 20)));
      }
    }
    things.sort((a, b) => a.$1.dy.compareTo(b.$1.dy));
    _wrap2(c, w, h, () {
      for (final (p, kind, hh, sd) in things) {
        final r = math.Random(sd);
        if (kind == 0) {
          _house(c, p - Offset(0, hh * 0.2), hh * 0.28);
        } else if (kind < 3) {
          _twig(c, p, hh * 0.55, [const Color(0xFFC0392B), const Color(0xFFE0A33A), const Color(0xFFEDE3CF)][r.nextInt(3)], r);
        } else {
          _fir(c, p, hh, greens[r.nextInt(greens.length)], r.nextInt(3), r);
        }
      }
    });
    _scatter(c, w, h, 62, 4, (p, u, r) {
      c.drawCircle(p, 5, Paint()..color = const Color(0xFFE8C15A));
      c.drawCircle(p + const Offset(2.5, -1.5), 4.4, Paint()..color = night);
    });
    _scatter(c, w, h, 63, 8, (p, u, r) => c.drawPath(_star(p, 4, 1.4, 4, 0), Paint()..color = const Color(0xFFF2D27A)));
  }),
];
