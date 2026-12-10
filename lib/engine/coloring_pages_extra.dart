part of 'coloring_pages.dart';

// Nuovi disegni da colorare: animali, paesaggi, mandala, stagioni e feste.
// Tutti originali, tracciati con forme chiuse perché il secchiello li riempia bene.

Path _oval(Offset c, double rx, double ry) => Path()..addOval(Rect.fromCenter(center: c, width: rx * 2, height: ry * 2));

Path _poly(List<Offset> pts) => Path()..addPolygon(pts, true);

/// Onde di [n] gobbe da [x0] a [x1] all'altezza [y].
Path _wave(double x0, double x1, double y, int n, double amp) {
  final p = Path()..moveTo(x0, y);
  final w = (x1 - x0) / n;
  for (var i = 0; i < n; i++) {
    p.quadraticBezierTo(x0 + w * (i + 0.5), y - amp, x0 + w * (i + 1), y);
  }
  return p;
}

/// Bordo a smerlo lungo un cerchio.
void _scallops(Canvas c, Offset cen, double r, int n, double depth, Paint ink) {
  final p = Path();
  for (var i = 0; i < n; i++) {
    final a0 = i * 2 * math.pi / n, a1 = (i + 1) * 2 * math.pi / n;
    final s = _polar(cen, r, a0), e = _polar(cen, r, a1), m = _polar(cen, r + depth, (a0 + a1) / 2);
    if (i == 0) p.moveTo(s.dx, s.dy);
    p.quadraticBezierTo(m.dx, m.dy, e.dx, e.dy);
  }
  c.drawPath(p..close(), ink);
}

// --- Animali ---------------------------------------------------------------

void _owl(Canvas c, Size s) {
  final ink = _ink(6);
  final cx = s.width / 2;
  // ramo
  c.drawPath(
      Path()
        ..moveTo(120, 1700)
        ..quadraticBezierTo(cx, 1640, s.width - 120, 1720)
        ..lineTo(s.width - 130, 1800)
        ..quadraticBezierTo(cx, 1730, 130, 1790)
        ..close(),
      ink);
  for (final x in [260.0, 1180.0]) {
    c.drawPath(_petal(Offset(x, 1700), Offset(x + 170, 1560), 50), ink);
    c.drawLine(Offset(x + 20, 1690), Offset(x + 150, 1575), ink);
  }
  // corpo e testa
  final body = Path()
    ..moveTo(cx - 330, 700)
    ..cubicTo(cx - 470, 1050, cx - 400, 1600, cx, 1660)
    ..cubicTo(cx + 400, 1600, cx + 470, 1050, cx + 330, 700)
    ..close();
  c.drawPath(body, ink);
  final head = Path()
    ..moveTo(cx - 360, 760)
    ..cubicTo(cx - 420, 480, cx - 380, 330, cx - 330, 250)
    ..lineTo(cx - 200, 390)
    ..quadraticBezierTo(cx, 330, cx + 200, 390)
    ..lineTo(cx + 330, 250)
    ..cubicTo(cx + 380, 330, cx + 420, 480, cx + 360, 760)
    ..quadraticBezierTo(cx, 860, cx - 360, 760)
    ..close();
  c.drawPath(head, ink);
  // occhi
  for (final d in [-1.0, 1.0]) {
    final e = Offset(cx + d * 165, 570);
    c.drawCircle(e, 150, ink);
    _scallops(c, e, 150, 14, 26, ink);
    c.drawCircle(e, 95, ink);
    c.drawCircle(e, 48, ink);
    c.drawCircle(e + const Offset(-18, -20), 14, ink);
  }
  c.drawPath(_poly([Offset(cx - 45, 690), Offset(cx + 45, 690), Offset(cx, 790)]), ink);
  // pancia a piume
  c.drawPath(_oval(Offset(cx, 1220), 250, 360), ink);
  for (var row = 0; row < 6; row++) {
    final y = 960.0 + row * 95;
    final half = math.sqrt(math.max(0, 1 - math.pow((y + 40 - 1220) / 360, 2))) * 250;
    final n = math.max(2, (half * 2 / 80).floor());
    final w = half * 2 / n;
    for (var i = 0; i < n; i++) {
      final x = cx - half + w * i;
      c.drawPath(
          Path()
            ..moveTo(x, y)
            ..quadraticBezierTo(x + w / 2, y + 80, x + w, y),
          ink);
    }
  }
  // ali
  for (final d in [-1.0, 1.0]) {
    c.drawPath(
        Path()
          ..moveTo(cx + d * 330, 860)
          ..quadraticBezierTo(cx + d * 520, 1150, cx + d * 330, 1520)
          ..quadraticBezierTo(cx + d * 300, 1150, cx + d * 330, 860)
          ..close(),
        ink);
    for (var k = 1; k < 4; k++) {
      c.drawLine(Offset(cx + d * (345 + k * 18), 900 + k * 140), Offset(cx + d * 330, 960 + k * 160), ink);
    }
  }
  // zampe
  for (final d in [-1.0, 1.0]) {
    for (var k = -1; k <= 1; k++) {
      c.drawPath(_oval(Offset(cx + d * 120 + k * 38, 1665), 20, 40), ink);
    }
  }
  // luna e stelle
  c.drawPath(
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(230, 250), radius: 130))
        ..addOval(Rect.fromCircle(center: const Offset(290, 210), radius: 115))
        ..fillType = PathFillType.evenOdd,
      ink);
  for (final p in [const Offset(1180, 180), const Offset(1300, 420), const Offset(160, 640), const Offset(1250, 820)]) {
    c.drawPath(_star(p, 55, 24, 5, -math.pi / 2), ink);
  }
}

void _turtle(Canvas c, Size s) {
  final ink = _ink(6);
  final cen = Offset(s.width / 2, s.height / 2 + 40);
  // zampe, testa e coda sotto il guscio
  for (final a in [-2.4, -0.75, 0.75, 2.4]) {
    final p = _polar(cen, 520, a);
    c.drawPath(_oval(p, 150, 95), ink);
    for (var k = -1; k <= 1; k++) {
      c.drawCircle(_polar(p, 120, a + k * 0.45), 22, ink);
    }
  }
  final head = _polar(cen, 720, 0);
  c.drawPath(_oval(head, 190, 150), ink);
  c.drawCircle(head + const Offset(60, -50), 34, ink);
  c.drawCircle(head + const Offset(68, -56), 12, ink);
  c.drawPath(
      Path()
        ..moveTo(head.dx + 70, head.dy + 40)
        ..quadraticBezierTo(head.dx + 120, head.dy + 80, head.dx + 175, head.dy + 30),
      ink);
  c.drawPath(_poly([_polar(cen, 560, math.pi - 0.1), _polar(cen, 760, math.pi), _polar(cen, 560, math.pi + 0.1)]), ink);
  // guscio
  final shell = _oval(cen, 600, 460);
  c.drawPath(shell, ink);
  c.drawPath(_oval(cen, 540, 405), ink);
  // esagoni del guscio
  c.save();
  c.clipPath(_oval(cen, 540, 405));
  const r = 120.0;
  final h = r * math.sqrt(3);
  for (var row = -4; row <= 4; row++) {
    for (var col = -4; col <= 4; col++) {
      final p = cen + Offset(col * r * 1.5, row * h + (col.isOdd ? h / 2 : 0));
      c.drawPath(_polygon(p, r - 10, 6, 0), ink);
      c.drawPath(_polygon(p, r * 0.5, 6, 0), ink);
    }
  }
  c.restore();
  // erba e sassi
  c.drawPath(_wave(0, s.width, s.height - 90, 18, 50), ink);
  for (final x in [180.0, 1750.0, 1900.0]) {
    c.drawPath(_oval(Offset(x, s.height - 150), 70, 40), ink);
  }
}

void _snail(Canvas c, Size s) {
  final ink = _ink(6);
  // corpo
  c.drawPath(
      Path()
        ..moveTo(300, 1180)
        ..quadraticBezierTo(250, 900, 420, 820)
        ..quadraticBezierTo(560, 760, 600, 900)
        ..lineTo(620, 1100)
        ..lineTo(1780, 1120)
        ..quadraticBezierTo(1880, 1150, 1800, 1200)
        ..lineTo(330, 1210)
        ..close(),
      ink);
  // antenne
  for (final d in [0.0, 70.0]) {
    c.drawPath(
        Path()
          ..moveTo(430 + d, 840)
          ..quadraticBezierTo(380 + d, 650, 330 + d * 1.6, 540),
        ink);
    c.drawCircle(Offset(330 + d * 1.6, 530), 34, ink);
  }
  c.drawCircle(const Offset(470, 930), 26, ink);
  c.drawPath(
      Path()
        ..moveTo(360, 1050)
        ..quadraticBezierTo(420, 1090, 480, 1040),
      ink);
  // guscio a spirale
  const cen = Offset(1150, 720);
  final spiral = Path();
  for (var t = 0.0; t <= 4 * math.pi; t += 0.05) {
    final r = 30 + t * 37;
    final p = _polar(cen, r, t - math.pi / 2);
    if (t == 0) {
      spiral.moveTo(p.dx, p.dy);
    } else {
      spiral.lineTo(p.dx, p.dy);
    }
  }
  c.drawCircle(cen, 30 + 4 * math.pi * 37, ink);
  c.drawPath(spiral, ink);
  // raggi sul guscio per fare tante zone
  for (var i = 0; i < 12; i++) {
    final a = i * math.pi / 6;
    c.drawLine(_polar(cen, 30, a), _polar(cen, 495, a), _ink(3));
  }
  // fiori e foglie
  for (final p in [const Offset(250, 1330), const Offset(900, 1330), const Offset(1600, 1330)]) {
    for (var i = 0; i < 6; i++) {
      c.drawPath(_roundPetal(p, _polar(p, 70, i * math.pi / 3), 32), ink);
    }
    c.drawCircle(p, 26, ink);
  }
  c.drawPath(_wave(0, s.width, 1230, 12, 40), ink);
}

void _whale(Canvas c, Size s) {
  final ink = _ink(6);
  // mare
  for (var k = 0; k < 4; k++) {
    c.drawPath(_wave(0, s.width, 1000 + k * 120.0, 10 + k * 2, 50), ink);
  }
  // balena
  final body = Path()
    ..moveTo(300, 900)
    ..cubicTo(260, 520, 760, 380, 1150, 520)
    ..cubicTo(1350, 590, 1450, 720, 1500, 820)
    ..quadraticBezierTo(1600, 760, 1700, 620)
    ..quadraticBezierTo(1750, 700, 1690, 800)
    ..quadraticBezierTo(1820, 820, 1880, 760)
    ..quadraticBezierTo(1800, 920, 1560, 940)
    ..quadraticBezierTo(1350, 1030, 900, 1010)
    ..quadraticBezierTo(380, 1000, 300, 900)
    ..close();
  c.drawPath(body, ink);
  c.drawPath(
      Path()
        ..moveTo(330, 870)
        ..quadraticBezierTo(800, 960, 1300, 900),
      ink);
  for (var i = 0; i < 6; i++) {
    final x = 480.0 + i * 130;
    c.drawLine(Offset(x, 895 + i * 6), Offset(x + 30, 990), ink);
  }
  c.drawCircle(const Offset(520, 720), 30, ink);
  c.drawPath(_petal(const Offset(820, 880), const Offset(980, 1060), 50), ink);
  // spruzzo
  for (final a in [-2.1, -1.57, -1.0]) {
    c.drawPath(_roundPetal(const Offset(700, 450), _polar(const Offset(700, 450), 230, a), 50), ink);
  }
  for (final p in [const Offset(560, 220), const Offset(700, 170), const Offset(840, 220)]) {
    c.drawCircle(p, 36, ink);
  }
  // sole e nuvole
  c.drawCircle(const Offset(1700, 230), 120, ink);
  for (var i = 0; i < 12; i++) {
    c.drawPath(_petal(_polar(const Offset(1700, 230), 140, i * math.pi / 6), _polar(const Offset(1700, 230), 210, i * math.pi / 6), 18), ink);
  }
  for (final p in [const Offset(1150, 200), const Offset(300, 260)]) {
    final cl = Path()
      ..addOval(Rect.fromCenter(center: p, width: 260, height: 120))
      ..addOval(Rect.fromCenter(center: p + const Offset(-80, -40), width: 160, height: 120))
      ..addOval(Rect.fromCenter(center: p + const Offset(60, -55), width: 180, height: 140));
    c.drawPath(cl, ink);
  }
}

void _cat(Canvas c, Size s) {
  final ink = _ink(6);
  final cx = s.width / 2;
  // cuscino
  c.drawPath(
      Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(220, 1560, s.width - 440, 300), const Radius.circular(120))),
      ink);
  for (var i = 1; i < 6; i++) {
    c.drawCircle(Offset(220 + (s.width - 440) * i / 6, 1710), 40, ink);
  }
  // coda
  c.drawPath(
      Path()
        ..moveTo(cx + 300, 1520)
        ..cubicTo(cx + 600, 1500, cx + 640, 1150, cx + 480, 1000)
        ..quadraticBezierTo(cx + 560, 1180, cx + 500, 1340)
        ..quadraticBezierTo(cx + 430, 1470, cx + 300, 1450)
        ..close(),
      ink);
  // corpo
  final body = Path()
    ..moveTo(cx - 200, 800)
    ..cubicTo(cx - 480, 1050, cx - 470, 1560, cx - 250, 1580)
    ..lineTo(cx + 250, 1580)
    ..cubicTo(cx + 470, 1560, cx + 480, 1050, cx + 200, 800)
    ..close();
  c.drawPath(body, ink);
  c.drawPath(_oval(Offset(cx, 1250), 180, 280), ink);
  for (final d in [-1.0, 1.0]) {
    c.drawPath(_oval(Offset(cx + d * 130, 1540), 95, 60), ink);
    for (var k = -1; k <= 1; k++) {
      c.drawLine(Offset(cx + d * 130 + k * 32, 1515), Offset(cx + d * 130 + k * 32, 1560), _ink(4));
    }
  }
  // testa
  final head = Path()
    ..moveTo(cx - 330, 640)
    ..lineTo(cx - 350, 260)
    ..lineTo(cx - 130, 400)
    ..quadraticBezierTo(cx, 370, cx + 130, 400)
    ..lineTo(cx + 350, 260)
    ..lineTo(cx + 330, 640)
    ..cubicTo(cx + 300, 880, cx - 300, 880, cx - 330, 640)
    ..close();
  c.drawPath(head, ink);
  for (final d in [-1.0, 1.0]) {
    c.drawPath(_poly([Offset(cx + d * 305, 330), Offset(cx + d * 310, 520), Offset(cx + d * 190, 420)]), ink);
    final e = Offset(cx + d * 130, 580);
    c.drawPath(_oval(e, 70, 55), ink);
    c.drawPath(_oval(e, 20, 48), ink);
    for (var k = -1; k <= 1; k++) {
      c.drawLine(Offset(cx + d * 110, 700 + k * 22), Offset(cx + d * 330, 680 + k * 45), _ink(4));
    }
  }
  c.drawPath(_poly([Offset(cx - 40, 660), Offset(cx + 40, 660), Offset(cx, 705)]), ink);
  c.drawPath(
      Path()
        ..moveTo(cx - 70, 740)
        ..quadraticBezierTo(cx - 35, 780, cx, 735)
        ..quadraticBezierTo(cx + 35, 780, cx + 70, 740),
      ink);
  // gomitolo
  const g = Offset(330, 1420);
  c.drawCircle(g, 140, ink);
  for (var i = -2; i <= 2; i++) {
    c.drawPath(
        Path()
          ..moveTo(g.dx - 130, g.dy + i * 45)
          ..quadraticBezierTo(g.dx, g.dy + i * 45 - 60, g.dx + 130, g.dy + i * 45),
        _ink(4));
  }
}

// --- Paesaggi --------------------------------------------------------------

void _mountains(Canvas c, Size s) {
  final ink = _ink(6);
  final w = s.width, h = s.height;
  // sole e raggi
  const sun = Offset(1024, 520);
  c.drawCircle(sun, 170, ink);
  for (var i = 0; i < 9; i++) {
    final a = math.pi + i * math.pi / 8;
    c.drawLine(_polar(sun, 210, a), _polar(sun, 420, a), ink);
  }
  // montagne a strati
  c.drawPath(
      _poly([Offset(0, 700), const Offset(380, 330), const Offset(620, 560), const Offset(900, 260), const Offset(1300, 640),
          const Offset(1620, 300), Offset(w, 620), Offset(w, h), Offset(0, h)]),
      ink);
  for (final p in [const Offset(380, 330), const Offset(900, 260), const Offset(1620, 300)]) {
    c.drawPath(
        _poly([p, p + const Offset(-90, 100), p + const Offset(-40, 80), p + const Offset(0, 120), p + const Offset(40, 80), p + const Offset(90, 100)]),
        ink);
  }
  c.drawPath(
      Path()
        ..moveTo(0, 880)
        ..quadraticBezierTo(500, 700, 1000, 860)
        ..quadraticBezierTo(1500, 1000, w, 800),
      ink);
  // lago
  c.drawPath(_oval(Offset(w / 2, 1140), 620, 140), ink);
  for (var k = 0; k < 3; k++) {
    c.drawPath(_wave(w / 2 - 400 + k * 80, w / 2 + 400 - k * 80, 1100 + k * 45.0, 6, 16), _ink(4));
  }
  // abeti
  for (final x in [150.0, 330.0, 1700.0, 1880.0]) {
    final base = 1330.0, top = base - 420;
    c.drawRect(Rect.fromLTWH(x - 25, base, 50, 70), ink);
    for (var k = 0; k < 3; k++) {
      final y = top + k * 120;
      c.drawPath(_poly([Offset(x, y), Offset(x - 90 - k * 30, y + 170), Offset(x + 90 + k * 30, y + 170)]), ink);
    }
  }
}

void _sailboat(Canvas c, Size s) {
  final ink = _ink(6);
  final w = s.width;
  // cielo
  c.drawCircle(const Offset(1700, 300), 150, ink);
  for (final p in [const Offset(400, 250), const Offset(1050, 180)]) {
    c.drawPath(
        Path()
          ..addOval(Rect.fromCenter(center: p, width: 300, height: 120))
          ..addOval(Rect.fromCenter(center: p + const Offset(-90, -45), width: 170, height: 130))
          ..addOval(Rect.fromCenter(center: p + const Offset(70, -60), width: 200, height: 150)),
        ink);
  }
  for (final p in [const Offset(700, 420), const Offset(820, 370), const Offset(1400, 480)]) {
    c.drawPath(
        Path()
          ..moveTo(p.dx - 50, p.dy)
          ..quadraticBezierTo(p.dx - 25, p.dy - 30, p.dx, p.dy)
          ..quadraticBezierTo(p.dx + 25, p.dy - 30, p.dx + 50, p.dy),
        ink);
  }
  // barca
  c.drawPath(_poly([const Offset(620, 1000), const Offset(1420, 1000), const Offset(1300, 1140), const Offset(740, 1140)]), ink);
  for (var i = 0; i < 4; i++) {
    c.drawCircle(Offset(820 + i * 140.0, 1070), 26, ink);
  }
  c.drawLine(const Offset(1000, 1000), const Offset(1000, 380), ink);
  c.drawPath(_poly([const Offset(1020, 400), const Offset(1020, 960), const Offset(1400, 960)]), ink);
  c.drawPath(_poly([const Offset(980, 450), const Offset(980, 960), const Offset(680, 960)]), ink);
  for (var k = 1; k < 4; k++) {
    final y = 400 + k * 140.0;
    c.drawLine(Offset(1020, y), Offset(1020 + (y - 400) / 560 * 380, y), _ink(4));
  }
  c.drawPath(_poly([const Offset(1000, 380), const Offset(1110, 410), const Offset(1000, 440)]), ink);
  // onde
  for (var k = 0; k < 4; k++) {
    c.drawPath(_wave(0, w, 1120 + k * 90.0, 9 + k, 45), ink);
  }
}

void _village(Canvas c, Size s) {
  final ink = _ink(6);
  final w = s.width;
  // colline e sole
  c.drawCircle(const Offset(1750, 260), 130, ink);
  c.drawPath(
      Path()
        ..moveTo(0, 620)
        ..quadraticBezierTo(500, 380, 1000, 560)
        ..quadraticBezierTo(1500, 740, w, 480),
      ink);
  // campanile
  c.drawRect(const Rect.fromLTWH(940, 300, 170, 800), ink);
  c.drawPath(_poly([const Offset(920, 300), const Offset(1025, 140), const Offset(1130, 300)]), ink);
  c.drawPath(Path()..addRRect(RRect.fromRectAndCorners(const Rect.fromLTWH(985, 360, 80, 120), topLeft: const Radius.circular(40), topRight: const Radius.circular(40))), ink);
  c.drawCircle(const Offset(1025, 590), 55, ink);
  c.drawLine(const Offset(1025, 590), const Offset(1025, 555), ink);
  c.drawLine(const Offset(1025, 590), const Offset(1050, 600), ink);
  // case
  final houses = [
    (80.0, 760.0, 260.0, 360.0),
    (340.0, 700.0, 280.0, 420.0),
    (620.0, 800.0, 300.0, 320.0),
    (1130.0, 760.0, 260.0, 360.0),
    (1390.0, 690.0, 300.0, 430.0),
    (1690.0, 790.0, 280.0, 330.0),
  ];
  for (final (x, y, hw, hh) in houses) {
    c.drawRect(Rect.fromLTWH(x, y, hw, hh), ink);
    c.drawPath(_poly([Offset(x - 25, y), Offset(x + hw / 2, y - 150), Offset(x + hw + 25, y)]), ink);
    c.drawRect(Rect.fromLTWH(x + hw * 0.6, y - 120, 40, 80), ink);
    c.drawPath(Path()..addRRect(RRect.fromRectAndCorners(Rect.fromLTWH(x + hw / 2 - 40, y + hh - 140, 80, 140), topLeft: const Radius.circular(40), topRight: const Radius.circular(40))), ink);
    for (final dx in [0.18, 0.62]) {
      final r = Rect.fromLTWH(x + hw * dx, y + 50, hw * 0.22, 90);
      c.drawRect(r, ink);
      c.drawLine(r.topCenter, r.bottomCenter, _ink(4));
    }
  }
  // strada e fiori
  c.drawPath(
      Path()
        ..moveTo(0, 1120)
        ..lineTo(w, 1120)
        ..moveTo(820, 1120)
        ..quadraticBezierTo(900, 1300, 760, 1448)
        ..moveTo(1230, 1120)
        ..quadraticBezierTo(1150, 1300, 1290, 1448),
      ink);
  for (var i = 0; i < 10; i++) {
    final p = Offset(i < 5 ? 80 + i * 140.0 : 1400 + (i - 5) * 140.0, 1300);
    for (var k = 0; k < 5; k++) {
      c.drawPath(_roundPetal(p, _polar(p, 50, k * 2 * math.pi / 5), 22), ink);
    }
    c.drawCircle(p, 18, ink);
  }
}

// --- Mandala ---------------------------------------------------------------

void _mandalaLotus(Canvas c, Size s) {
  final ink = _ink(6);
  final cen = Offset(s.width / 2, s.height / 2);
  c.drawCircle(cen, 60, ink);
  c.drawPath(_star(cen, 60, 30, 8, 0), ink);
  final rings = [(8, 60.0, 200.0, 70.0), (16, 200.0, 380.0, 60.0), (24, 380.0, 560.0, 55.0), (32, 560.0, 740.0, 50.0)];
  for (var k = 0; k < rings.length; k++) {
    final (n, r0, r1, wd) = rings[k];
    c.drawCircle(cen, r1, ink);
    for (var i = 0; i < n; i++) {
      final a = i * 2 * math.pi / n + (k.isOdd ? math.pi / n : 0);
      c.drawPath(_roundPetal(_polar(cen, r0, a), _polar(cen, r1 - 30, a), wd), ink);
      c.drawPath(_petal(_polar(cen, r0 + (r1 - r0) * 0.25, a), _polar(cen, r1 - 70, a), wd * 0.35), ink);
    }
  }
  _scallops(c, cen, 740, 48, 60, ink);
  for (var i = 0; i < 48; i++) {
    c.drawCircle(_polar(cen, 770, (i + 0.5) * 2 * math.pi / 48), 14, ink);
  }
  c.drawCircle(cen, 860, ink);
  _scallops(c, cen, 860, 36, 90, ink);
  for (var i = 0; i < 36; i++) {
    final a = (i + 0.5) * 2 * math.pi / 36;
    c.drawPath(_petal(_polar(cen, 870, a), _polar(cen, 935, a), 18), ink);
  }
}

void _mandalaStar(Canvas c, Size s) {
  final ink = _ink(6);
  final cen = Offset(s.width / 2, s.height / 2);
  c.drawCircle(cen, 950, ink);
  for (var k = 0; k < 5; k++) {
    final r = 900.0 - k * 170;
    c.drawPath(_star(cen, r, r * 0.62, 12, k.isEven ? -math.pi / 2 : -math.pi / 2 + math.pi / 12), ink);
  }
  for (var i = 0; i < 12; i++) {
    final a = -math.pi / 2 + i * math.pi / 6;
    c.drawCircle(_polar(cen, 700, a), 48, ink);
    c.drawPath(_petal(_polar(cen, 260, a), _polar(cen, 470, a), 40), ink);
    c.drawCircle(_polar(cen, 930, a + math.pi / 12), 40, ink);
  }
  c.drawCircle(cen, 120, ink);
  for (var i = 0; i < 8; i++) {
    c.drawPath(_roundPetal(cen, _polar(cen, 115, i * math.pi / 4), 40), ink);
  }
}

void _mandalaWaves(Canvas c, Size s) {
  final ink = _ink(6);
  final cen = Offset(s.width / 2, s.height / 2);
  for (var k = 0; k < 7; k++) {
    final r = 140.0 + k * 125;
    final n = 10 + k * 4;
    final p = Path();
    for (var i = 0; i <= 360; i++) {
      final a = i * math.pi / 180;
      final rr = r + 28 * math.sin(a * n);
      final q = _polar(cen, rr, a);
      if (i == 0) {
        p.moveTo(q.dx, q.dy);
      } else {
        p.lineTo(q.dx, q.dy);
      }
    }
    c.drawPath(p..close(), ink);
    for (var i = 0; i < n; i++) {
      final a = (i + 0.25) * 2 * math.pi / n;
      c.drawCircle(_polar(cen, r + 62, a), 12 + k * 1.5, ink);
    }
  }
  c.drawCircle(cen, 990, ink);
  c.drawCircle(cen, 70, ink);
  for (var i = 0; i < 6; i++) {
    c.drawPath(_petal(_polar(cen, 70, i * math.pi / 3), _polar(cen, 135, i * math.pi / 3), 25), ink);
  }
}

// --- Stagioni e feste ------------------------------------------------------

Path _maple(Offset c, double r, double rot) {
  final pts = <Offset>[];
  const prof = [1.0, 0.55, 0.8, 0.5, 0.95, 0.45, 0.75, 0.42, 0.62, 0.0];
  // mezza foglia dalla punta al picciolo, poi specchiata
  final half = <Offset>[];
  for (var i = 0; i < prof.length; i++) {
    final a = i * math.pi / (prof.length - 1);
    half.add(Offset(math.sin(a) * r * prof[i], -math.cos(a) * r * prof[i]));
  }
  pts.addAll(half);
  pts.addAll(half.reversed.skip(1).map((p) => Offset(-p.dx, p.dy)));
  final rot2 = pts.map((p) => c + Offset(p.dx * math.cos(rot) - p.dy * math.sin(rot), p.dx * math.sin(rot) + p.dy * math.cos(rot))).toList();
  return _poly(rot2);
}

void _autumn(Canvas c, Size s) {
  final ink = _ink(6);
  final rnd = math.Random(7);
  final spots = [
    const Offset(330, 330), const Offset(900, 260), const Offset(1500, 340), const Offset(1820, 900),
    const Offset(250, 1000), const Offset(760, 800), const Offset(1300, 900), const Offset(1100, 1250),
    const Offset(520, 1280), const Offset(1700, 1320),
  ];
  for (var i = 0; i < spots.length; i++) {
    final p = spots[i];
    final rot = rnd.nextDouble() * math.pi * 2;
    if (i.isEven) {
      final leaf = _maple(p, 210, rot);
      c.drawPath(leaf, ink);
      for (var k = -2; k <= 2; k++) {
        c.drawLine(p, p + Offset(math.sin(rot + k * 0.6), -math.cos(rot + k * 0.6)) * 170, _ink(4));
      }
    } else {
      final tip = _polar(p, 200, rot), base = _polar(p, -200, rot);
      c.drawPath(_petal(base, tip, 110), ink);
      c.drawLine(base, tip, _ink(4));
      for (var k = 1; k < 4; k++) {
        final m = Offset.lerp(base, tip, k / 4)!;
        c.drawLine(m, _polar(m, 80, rot - 0.9), _ink(4));
        c.drawLine(m, _polar(m, 80, rot + 0.9), _ink(4));
      }
    }
  }
  // ghiande
  for (final p in [const Offset(1250, 560), const Offset(560, 620), const Offset(1650, 650)]) {
    c.drawPath(_oval(p + const Offset(0, 40), 60, 80), ink);
    c.drawPath(
        Path()
          ..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: p - const Offset(0, 25), width: 150, height: 70), const Radius.circular(35))),
        ink);
    c.drawLine(p - const Offset(0, 60), p - const Offset(-10, 100), ink);
  }
}

Path _snowArm(Offset c, double r, double a) {
  final p = Path()
    ..moveTo(c.dx, c.dy)
    ..lineTo(_polar(c, r, a).dx, _polar(c, r, a).dy);
  for (final f in [0.45, 0.7]) {
    final m = _polar(c, r * f, a);
    for (final d in [-0.7, 0.7]) {
      final e = _polar(m, r * 0.28, a + d);
      p
        ..moveTo(m.dx, m.dy)
        ..lineTo(e.dx, e.dy);
    }
  }
  return p;
}

void _snowflakes(Canvas c, Size s) {
  final ink = _ink(6);
  final flakes = [
    (const Offset(1024, 724), 420.0),
    (const Offset(300, 300), 200.0),
    (const Offset(1750, 300), 220.0),
    (const Offset(300, 1180), 210.0),
    (const Offset(1750, 1160), 200.0),
    (const Offset(1024, 150), 110.0),
    (const Offset(1024, 1330), 100.0),
    (const Offset(600, 720), 90.0),
    (const Offset(1450, 720), 90.0),
  ];
  for (final (p, r) in flakes) {
    c.drawPath(_polygon(p, r * 0.3, 6, 0), ink);
    c.drawPath(_star(p, r * 0.22, r * 0.12, 6, math.pi / 6), ink);
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      c.drawPath(_snowArm(_polar(p, r * 0.3, a), r * 0.7, a), ink);
      c.drawPath(_petal(_polar(p, r * 0.3, a + math.pi / 6), _polar(p, r * 0.75, a + math.pi / 6), r * 0.1), ink);
    }
  }
}

void _christmasTree(Canvas c, Size s) {
  final ink = _ink(6);
  final cx = s.width / 2;
  // tronco e regali
  c.drawRect(Rect.fromLTWH(cx - 70, 1700, 140, 150), ink);
  for (final (x, w, h) in [(cx - 520, 300.0, 220.0), (cx + 230, 280.0, 260.0), (cx - 230, 200.0, 150.0)]) {
    final r = Rect.fromLTWH(x, 1880 - h, w, h);
    c.drawRect(r, ink);
    c.drawLine(Offset(r.center.dx, r.top), Offset(r.center.dx, r.bottom), ink);
    c.drawLine(Offset(r.left, r.center.dy), Offset(r.right, r.center.dy), ink);
    c.drawPath(_petal(Offset(r.center.dx, r.top), Offset(r.center.dx - 70, r.top - 50), 25), ink);
    c.drawPath(_petal(Offset(r.center.dx, r.top), Offset(r.center.dx + 70, r.top - 50), 25), ink);
  }
  c.drawLine(Offset(60, 1880), Offset(s.width - 60, 1880), ink);
  // chioma a quattro piani con orlo a festoni
  for (var k = 0; k < 4; k++) {
    final top = 320.0 + k * 300, bottom = top + 460, half = 260.0 + k * 140;
    final p = Path()
      ..moveTo(cx, top)
      ..lineTo(cx + half, bottom);
    final n = 4 + k * 2;
    for (var i = 0; i < n; i++) {
      final x0 = cx + half - i * 2 * half / n, x1 = x0 - 2 * half / n;
      p.quadraticBezierTo((x0 + x1) / 2, bottom + 60, x1, bottom);
    }
    c.drawPath(p..close(), ink);
    // ghirlanda
    c.drawPath(
        Path()
          ..moveTo(cx - half * 0.55, top + 260)
          ..quadraticBezierTo(cx, top + 340, cx + half * 0.55, top + 230),
        ink);
  }
  // palline
  final rnd = math.Random(3);
  for (var i = 0; i < 16; i++) {
    final y = 520.0 + rnd.nextDouble() * 1100;
    final maxX = (y - 320) / 1360 * 600 + 100;
    final p = Offset(cx + (rnd.nextDouble() * 2 - 1) * maxX * 0.75, y);
    c.drawCircle(p, 42, ink);
    c.drawLine(p - const Offset(36, 0), p + const Offset(36, 0), _ink(4));
  }
  // stella
  c.drawPath(_star(Offset(cx, 250), 150, 65, 5, -math.pi / 2), ink);
  c.drawPath(_star(Offset(cx, 255), 70, 30, 5, -math.pi / 2), ink);
}

void _easterEggs(Canvas c, Size s) {
  final ink = _ink(6);
  Path egg(Offset ct, double w, double h) => Path()
    ..moveTo(ct.dx, ct.dy - h / 2)
    ..cubicTo(ct.dx + w * 0.62, ct.dy - h / 2, ct.dx + w * 0.55, ct.dy + h / 2, ct.dx, ct.dy + h / 2)
    ..cubicTo(ct.dx - w * 0.55, ct.dy + h / 2, ct.dx - w * 0.62, ct.dy - h / 2, ct.dx, ct.dy - h / 2)
    ..close();
  final eggs = [
    (const Offset(460, 650), 0),
    (const Offset(1024, 560), 1),
    (const Offset(1590, 650), 2),
  ];
  for (final (p, kind) in eggs) {
    const w = 440.0, h = 620.0;
    final e = egg(p, w, h);
    c.drawPath(e, ink);
    c.save();
    c.clipPath(e);
    switch (kind) {
      case 0:
        for (var k = -2; k <= 2; k++) {
          c.drawPath(_wave(p.dx - w, p.dx + w, p.dy + k * 110.0, 6, k.isEven ? 40 : -40), ink);
        }
      case 1:
        for (var k = -1; k <= 1; k++) {
          c.drawLine(Offset(p.dx - w, p.dy + k * 170.0 - 40), Offset(p.dx + w, p.dy + k * 170.0 - 40), ink);
          c.drawLine(Offset(p.dx - w, p.dy + k * 170.0 + 40), Offset(p.dx + w, p.dy + k * 170.0 + 40), ink);
        }
        for (var i = -2; i <= 2; i++) {
          c.drawCircle(Offset(p.dx + i * 90.0, p.dy), 30, ink);
          c.drawPath(_star(Offset(p.dx + i * 90.0 + 45, p.dy - 170), 28, 12, 5, -math.pi / 2), ink);
          c.drawPath(_star(Offset(p.dx + i * 90.0 + 45, p.dy + 170), 28, 12, 5, -math.pi / 2), ink);
        }
      default:
        for (var i = -3; i <= 3; i++) {
          c.drawLine(Offset(p.dx + i * 110.0 - 300, p.dy - 400), Offset(p.dx + i * 110.0 + 300, p.dy + 400), ink);
          c.drawLine(Offset(p.dx + i * 110.0 + 300, p.dy - 400), Offset(p.dx + i * 110.0 - 300, p.dy + 400), ink);
        }
    }
    c.restore();
  }
  // cestino ed erba
  c.drawPath(
      Path()
        ..moveTo(150, 980)
        ..lineTo(s.width - 150, 980)
        ..lineTo(s.width - 300, 1380)
        ..lineTo(300, 1380)
        ..close(),
      ink);
  for (var k = 1; k < 4; k++) {
    final y = 980 + k * 100.0;
    final inset = 150 + (y - 980) / 400 * 150;
    c.drawLine(Offset(inset, y), Offset(s.width - inset, y), _ink(4));
  }
  c.drawPath(_wave(150, s.width - 150, 980, 20, 70), ink);
  for (final x in [330.0, 1700.0]) {
    for (var k = 0; k < 5; k++) {
      c.drawPath(_roundPetal(Offset(x, 230), _polar(Offset(x, 230), 80, k * 2 * math.pi / 5 - math.pi / 2), 36), ink);
    }
    c.drawCircle(Offset(x, 230), 30, ink);
  }
}

void _tulips(Canvas c, Size s) {
  final ink = _ink(6);
  final xs = [320.0, 720.0, 1100.0, 1450.0, 1780.0];
  for (var i = 0; i < xs.length; i++) {
    final x = xs[i];
    final top = 560.0 + (i.isEven ? 0 : 180);
    // stelo e foglie
    c.drawPath(
        Path()
          ..moveTo(x - 14, top + 280)
          ..lineTo(x - 14, 1700)
          ..lineTo(x + 14, 1700)
          ..lineTo(x + 14, top + 280)
          ..close(),
        ink);
    c.drawPath(_petal(Offset(x, 1600), Offset(x + (i.isEven ? 220 : -220), 1080), 70), ink);
    // fiore
    final f = Path()
      ..moveTo(x - 150, top)
      ..lineTo(x - 75, top + 90)
      ..lineTo(x, top - 10)
      ..lineTo(x + 75, top + 90)
      ..lineTo(x + 150, top)
      ..cubicTo(x + 170, top + 220, x + 90, top + 300, x, top + 300)
      ..cubicTo(x - 90, top + 300, x - 170, top + 220, x - 150, top)
      ..close();
    c.drawPath(f, ink);
    c.drawPath(_petal(Offset(x, top + 290), Offset(x, top + 40), 55), ink);
  }
  // farfalla e terra
  const b = Offset(1000, 260);
  for (final d in [-1.0, 1.0]) {
    c.drawPath(_roundPetal(b, b + Offset(d * 160, -90), 70), ink);
    c.drawPath(_roundPetal(b, b + Offset(d * 120, 100), 55), ink);
  }
  c.drawPath(_oval(b, 18, 80), ink);
  c.drawPath(_wave(0, s.width, 1720, 10, -60), ink);
  c.drawLine(Offset(0, 1880), Offset(s.width, 1880), ink);
  for (var i = 0; i < 9; i++) {
    c.drawPath(_oval(Offset(120 + i * 230.0, 1800), 50, 26), _ink(4));
  }
}

void _iceCreams(Canvas c, Size s) {
  final ink = _ink(6);
  for (final (x, scoops) in [(420.0, 2), (1024.0, 3), (1630.0, 2)]) {
    // cono a griglia
    final cone = _poly([Offset(x - 150, 1000), Offset(x + 150, 1000), Offset(x, 1700)]);
    c.drawPath(cone, ink);
    c.save();
    c.clipPath(cone);
    for (var k = -6; k <= 6; k++) {
      c.drawLine(Offset(x + k * 70.0 - 300, 900), Offset(x + k * 70.0 + 300, 1800), _ink(4));
      c.drawLine(Offset(x + k * 70.0 + 300, 900), Offset(x + k * 70.0 - 300, 1800), _ink(4));
    }
    c.restore();
    // palline
    for (var i = 0; i < scoops; i++) {
      final y = 900.0 - i * 230;
      c.drawPath(
          Path()
            ..moveTo(x - 190, y + 90)
            ..cubicTo(x - 220, y - 220, x + 220, y - 220, x + 190, y + 90)
            ..quadraticBezierTo(x + 140, y + 140, x + 95, y + 90)
            ..quadraticBezierTo(x + 50, y + 140, x, y + 90)
            ..quadraticBezierTo(x - 50, y + 140, x - 95, y + 90)
            ..quadraticBezierTo(x - 140, y + 140, x - 190, y + 90)
            ..close(),
          ink);
      for (var k = 0; k < 4; k++) {
        c.drawPath(_oval(Offset(x - 90 + k * 60.0, y - 40 + (k.isEven ? 0 : 40)), 14, 7), _ink(4));
      }
    }
    final top = 900.0 - (scoops - 1) * 230 - 150;
    c.drawCircle(Offset(x, top - 30), 50, ink);
    c.drawPath(
        Path()
          ..moveTo(x, top - 80)
          ..quadraticBezierTo(x + 30, top - 160, x + 90, top - 180),
        ink);
  }
  // sole
  c.drawCircle(const Offset(1850, 180), 100, ink);
  for (var i = 0; i < 10; i++) {
    c.drawLine(_polar(const Offset(1850, 180), 130, i * math.pi / 5), _polar(const Offset(1850, 180), 180, i * math.pi / 5), ink);
  }
}

void _pumpkins(Canvas c, Size s) {
  final ink = _ink(6);
  for (final (p, sc, face) in [(const Offset(560, 900), 1.0, true), (const Offset(1420, 980), 0.8, false), (const Offset(1000, 1250), 0.55, true)]) {
    final w = 380 * sc, h = 300 * sc;
    for (var k = -2; k <= 2; k++) {
      c.drawPath(_oval(p + Offset(k * w * 0.32, 0), w * (k == 0 ? 0.42 : 0.38), h), ink);
    }
    c.drawPath(
        Path()
          ..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: p - Offset(0, h + 40 * sc), width: 70 * sc, height: 120 * sc), Radius.circular(20 * sc))),
        ink);
    c.drawPath(_petal(p - Offset(0, h + 20 * sc), p - Offset(-180 * sc, h + 90 * sc), 50 * sc), ink);
    if (face) {
      for (final d in [-1.0, 1.0]) {
        c.drawPath(_poly([p + Offset(d * 140 * sc, -110 * sc), p + Offset(d * 60 * sc, -40 * sc), p + Offset(d * 200 * sc, -30 * sc)]), ink);
      }
      c.drawPath(_poly([p + Offset(-30 * sc, 10 * sc), p + Offset(30 * sc, 10 * sc), p + Offset(0, 60 * sc)]), ink);
      c.drawPath(
          Path()
            ..moveTo(p.dx - 220 * sc, p.dy + 100 * sc)
            ..lineTo(p.dx - 130 * sc, p.dy + 130 * sc)
            ..lineTo(p.dx - 90 * sc, p.dy + 90 * sc)
            ..lineTo(p.dx - 30 * sc, p.dy + 140 * sc)
            ..lineTo(p.dx + 30 * sc, p.dy + 90 * sc)
            ..lineTo(p.dx + 90 * sc, p.dy + 140 * sc)
            ..lineTo(p.dx + 130 * sc, p.dy + 90 * sc)
            ..lineTo(p.dx + 220 * sc, p.dy + 100 * sc)
            ..quadraticBezierTo(p.dx, p.dy + 260 * sc, p.dx - 220 * sc, p.dy + 100 * sc)
            ..close(),
          ink);
    }
  }
  // luna, stelle e pipistrelli stilizzati
  c.drawCircle(const Offset(1650, 300), 170, ink);
  c.drawCircle(const Offset(1600, 260), 40, _ink(4));
  c.drawCircle(const Offset(1720, 360), 28, _ink(4));
  for (final p in [const Offset(250, 250), const Offset(850, 180), const Offset(1150, 380)]) {
    c.drawPath(_star(p, 50, 22, 5, -math.pi / 2), ink);
  }
  for (final p in [const Offset(480, 420), const Offset(1250, 200)]) {
    final bat = Path()
      ..moveTo(p.dx, p.dy)
      ..quadraticBezierTo(p.dx - 60, p.dy - 70, p.dx - 160, p.dy - 40)
      ..quadraticBezierTo(p.dx - 120, p.dy - 10, p.dx - 130, p.dy + 30)
      ..quadraticBezierTo(p.dx - 70, p.dy, p.dx, p.dy + 40)
      ..quadraticBezierTo(p.dx + 70, p.dy, p.dx + 130, p.dy + 30)
      ..quadraticBezierTo(p.dx + 120, p.dy - 10, p.dx + 160, p.dy - 40)
      ..quadraticBezierTo(p.dx + 60, p.dy - 70, p.dx, p.dy)
      ..close();
    c.drawPath(bat, ink);
  }
  c.drawPath(_wave(0, s.width, 1350, 8, 60), ink);
}
