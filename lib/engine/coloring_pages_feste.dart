part of 'coloring_pages.dart';

// Disegni da colorare ricchi (stile «zentangle»): sagome grandi divise in zone,
// ogni zona con un motivo diverso, cornici ornamentali. Ricorrenze dell'anno e animali.

const double _wOut = 8, _wIn = 5, _wPat = 3.6;

Paint _penna(double w) => _ink(w);

Path _inter(Path a, Path b) => Path.combine(PathOperation.intersect, a, b);
Path _meno(Path a, Path b) => Path.combine(PathOperation.difference, a, b);

/// Motivi per riempire una zona.
enum _M { squame, puntini, righe, zigzag, onde, cerchi, petali, griglia, rombi, archi, spirali, foglie, stelle, pois }

/// Riempie [zona] con il motivo [m]; [s] è la grandezza della cella.
void _motivo(Canvas c, Path zona, _M m, {double s = 70, double ang = 0, bool bordo = true}) {
  final b = zona.getBounds().inflate(s * 2);
  final p = _penna(_wPat);
  c.save();
  c.clipPath(zona);
  final cx = b.center.dx, cy = b.center.dy;
  c.translate(cx, cy);
  c.rotate(ang);
  c.translate(-cx, -cy);
  final big = Rect.fromCenter(center: b.center, width: b.longestSide * 1.5, height: b.longestSide * 1.5);
  switch (m) {
    case _M.squame:
      var row = 0;
      for (var y = big.top; y < big.bottom; y += s * 0.5, row++) {
        for (var x = big.left + (row.isOdd ? s / 2 : 0); x < big.right; x += s) {
          c.drawArc(Rect.fromCenter(center: Offset(x, y), width: s, height: s), 0, math.pi, false, p);
        }
      }
    case _M.puntini:
      var row = 0;
      for (var y = big.top; y < big.bottom; y += s * 0.8, row++) {
        for (var x = big.left + (row.isOdd ? s / 2 : 0); x < big.right; x += s) {
          c.drawCircle(Offset(x, y), s * 0.16, p);
        }
      }
    case _M.pois:
      var row = 0;
      for (var y = big.top; y < big.bottom; y += s * 0.9, row++) {
        for (var x = big.left + (row.isOdd ? s / 2 : 0); x < big.right; x += s) {
          c.drawCircle(Offset(x, y), s * 0.3, p);
        }
      }
    case _M.righe:
      for (var x = big.left; x < big.right; x += s * 0.45) {
        c.drawLine(Offset(x, big.top), Offset(x, big.bottom), p);
      }
    case _M.zigzag:
      for (var y = big.top; y < big.bottom; y += s * 0.55) {
        final path = Path()..moveTo(big.left, y);
        var up = true;
        for (var x = big.left; x < big.right; x += s * 0.5) {
          path.lineTo(x + s * 0.5, y + (up ? -s * 0.28 : s * 0.28) + s * 0.28 * 0);
          up = !up;
        }
        c.drawPath(path, p);
      }
    case _M.onde:
      for (var y = big.top; y < big.bottom; y += s * 0.5) {
        final path = Path()..moveTo(big.left, y);
        for (var x = big.left; x < big.right; x += s) {
          path.quadraticBezierTo(x + s * 0.25, y - s * 0.25, x + s * 0.5, y);
          path.quadraticBezierTo(x + s * 0.75, y + s * 0.25, x + s, y);
        }
        c.drawPath(path, p);
      }
    case _M.cerchi:
      var row = 0;
      for (var y = big.top; y < big.bottom; y += s * 0.87, row++) {
        for (var x = big.left + (row.isOdd ? s / 2 : 0); x < big.right; x += s) {
          c.drawCircle(Offset(x, y), s * 0.45, p);
          c.drawCircle(Offset(x, y), s * 0.22, p);
        }
      }
    case _M.petali:
      var row = 0;
      for (var y = big.top; y < big.bottom; y += s * 0.9, row++) {
        for (var x = big.left + (row.isOdd ? s / 2 : 0); x < big.right; x += s) {
          final o = Offset(x, y);
          for (var k = 0; k < 4; k++) {
            c.drawPath(_petal(o, _polar(o, s * 0.42, k * math.pi / 2 + math.pi / 4), s * 0.12), p);
          }
        }
      }
    case _M.griglia:
      for (var x = big.left; x < big.right; x += s * 0.6) {
        c.drawLine(Offset(x, big.top), Offset(x, big.bottom), p);
      }
      for (var y = big.top; y < big.bottom; y += s * 0.6) {
        c.drawLine(Offset(big.left, y), Offset(big.right, y), p);
      }
    case _M.rombi:
      for (var k = -60; k < 60; k++) {
        final o = k * s * 0.6;
        c.drawLine(Offset(big.left + o, big.top), Offset(big.left + o + big.height, big.bottom), p);
        c.drawLine(Offset(big.right - o, big.top), Offset(big.right - o - big.height, big.bottom), p);
      }
    case _M.archi:
      var row = 0;
      for (var y = big.top; y < big.bottom; y += s * 0.55, row++) {
        for (var x = big.left + (row.isOdd ? s / 2 : 0); x < big.right; x += s) {
          c.drawArc(Rect.fromCenter(center: Offset(x, y), width: s, height: s), math.pi, math.pi, false, p);
          c.drawArc(Rect.fromCenter(center: Offset(x, y), width: s * 0.5, height: s * 0.5), math.pi, math.pi, false, p);
        }
      }
    case _M.spirali:
      var row = 0;
      for (var y = big.top; y < big.bottom; y += s * 1.0, row++) {
        for (var x = big.left + (row.isOdd ? s / 2 : 0); x < big.right; x += s) {
          final path = Path();
          for (var t = 0.0; t < 3 * math.pi; t += 0.3) {
            final q = Offset(x, y) + Offset(math.cos(t), math.sin(t)) * (s * 0.04 + t * s * 0.045);
            if (t == 0) {
              path.moveTo(q.dx, q.dy);
            } else {
              path.lineTo(q.dx, q.dy);
            }
          }
          c.drawPath(path, p);
        }
      }
    case _M.foglie:
      var row = 0;
      for (var y = big.top; y < big.bottom; y += s * 0.75, row++) {
        for (var x = big.left + (row.isOdd ? s / 2 : 0); x < big.right; x += s) {
          final a = Offset(x - s * 0.35, y + s * 0.2), z = Offset(x + s * 0.35, y - s * 0.2);
          c.drawPath(_petal(a, z, s * 0.2), p);
          c.drawLine(a, z, p);
        }
      }
    case _M.stelle:
      var row = 0;
      for (var y = big.top; y < big.bottom; y += s * 0.9, row++) {
        for (var x = big.left + (row.isOdd ? s / 2 : 0); x < big.right; x += s) {
          c.drawPath(_star(Offset(x, y), s * 0.32, s * 0.14, 5, -math.pi / 2), p);
        }
      }
  }
  c.restore();
  if (bordo) c.drawPath(zona, _penna(_wIn));
}

/// Divide [forma] in bande orizzontali curve e riempie ciascuna con un motivo.
void _bande(Canvas c, Path forma, List<double> tagli, List<_M> motivi,
    {double curva = 0, double s = 60, bool linee = true}) {
  final b = forma.getBounds();
  final ys = [b.top - 10, ...tagli, b.bottom + 10];
  for (var i = 0; i < ys.length - 1; i++) {
    final y0 = ys[i], y1 = ys[i + 1];
    final band = Path()
      ..moveTo(b.left - 50, y0)
      ..quadraticBezierTo(b.center.dx, y0 + curva, b.right + 50, y0)
      ..lineTo(b.right + 50, y1)
      ..quadraticBezierTo(b.center.dx, y1 + curva, b.left - 50, y1)
      ..close();
    final z = _inter(forma, band);
    _motivo(c, z, motivi[i % motivi.length], s: s, bordo: false);
    if (linee && i > 0) {
      c.save();
      c.clipPath(forma);
      c.drawPath(
          Path()
            ..moveTo(b.left - 50, y0)
            ..quadraticBezierTo(b.center.dx, y0 + curva, b.right + 50, y0),
          _penna(_wIn));
      c.restore();
    }
  }
  c.drawPath(forma, _penna(_wOut));
}

/// Fogliolina d'agrifoglio.
Path _agrifoglio(Offset a, Offset b, double w) {
  final d = b - a;
  final l = d.distance;
  final u = d / l, n = Offset(-u.dy, u.dx);
  final p = Path()..moveTo(a.dx, a.dy);
  const k = 4;
  for (var i = 1; i <= k; i++) {
    final t = i / k;
    final m = a + d * (t - 0.5 / k);
    final e = a + d * t;
    final wid = w * math.sin(math.pi * (t - 0.5 / k));
    final q = m + n * wid * 1.25;
    p.quadraticBezierTo(q.dx, q.dy, (e + n * (i == k ? 0 : w * math.sin(math.pi * t) * 0.7)).dx,
        (e + n * (i == k ? 0 : w * math.sin(math.pi * t) * 0.7)).dy);
  }
  for (var i = k; i >= 1; i--) {
    final t = (i - 1) / k;
    final m = a + d * (t + 0.5 / k);
    final e = a + d * t;
    final wid = w * math.sin(math.pi * (t + 0.5 / k));
    final q = m - n * wid * 1.25;
    final ee = e - n * (i == 1 ? 0 : w * math.sin(math.pi * t) * 0.7);
    p.quadraticBezierTo(q.dx, q.dy, ee.dx, ee.dy);
  }
  return p..close();
}

void _fiocco(Canvas c, Offset o, double s) {
  final ink = _penna(_wOut);
  for (final d in [-1.0, 1.0]) {
    final ala = Path()
      ..moveTo(o.dx, o.dy)
      ..cubicTo(o.dx + d * s * 0.6, o.dy - s * 0.7, o.dx + d * s * 1.1, o.dy - s * 0.3, o.dx + d * s * 0.9, o.dy + s * 0.05)
      ..cubicTo(o.dx + d * s * 0.7, o.dy + s * 0.35, o.dx + d * s * 0.3, o.dy + s * 0.1, o.dx, o.dy)
      ..close();
    _motivo(c, ala, _M.righe, s: s * 0.25, ang: d * 0.5);
    final coda = Path()
      ..moveTo(o.dx + d * s * 0.08, o.dy + s * 0.05)
      ..quadraticBezierTo(o.dx + d * s * 0.35, o.dy + s * 0.6, o.dx + d * s * 0.25, o.dy + s * 1.1)
      ..lineTo(o.dx + d * s * 0.42, o.dy + s * 1.0)
      ..quadraticBezierTo(o.dx + d * s * 0.55, o.dy + s * 0.55, o.dx + d * s * 0.2, o.dy + s * 0.02)
      ..close();
    _motivo(c, coda, _M.puntini, s: s * 0.18);
  }
  c.drawOval(Rect.fromCenter(center: o, width: s * 0.3, height: s * 0.26), Paint()..color = const Color(0xFFFFFFFF));
  c.drawOval(Rect.fromCenter(center: o, width: s * 0.3, height: s * 0.26), ink);
}

// ===========================================================================
// Natale e inverno

void _pallinaNatale(Canvas c, Size s) {
  final cen = Offset(s.width / 2, s.height * 0.56);
  const r = 640.0;
  // filo e gancio
  c.drawLine(Offset(cen.dx, 0), Offset(cen.dx, cen.dy - r - 120), _penna(_wIn));
  final cap = Rect.fromCenter(center: Offset(cen.dx, cen.dy - r - 50), width: 220, height: 130);
  _motivo(c, Path()..addRRect(RRect.fromRectAndRadius(cap, const Radius.circular(18))), _M.righe, s: 40);
  c.drawCircle(Offset(cen.dx, cen.dy - r - 140), 34, _penna(_wIn));
  final sfera = Path()..addOval(Rect.fromCircle(center: cen, radius: r));
  _bande(c, sfera, [cen.dy - 420, cen.dy - 250, cen.dy - 60, cen.dy + 60, cen.dy + 250, cen.dy + 420],
      [_M.squame, _M.puntini, _M.zigzag, _M.cerchi, _M.zigzag, _M.petali, _M.squame], curva: 60, s: 64);
  // fascia centrale con stelle
  for (var i = -3; i <= 3; i++) {
    final p = Offset(cen.dx + i * 170.0, cen.dy + 30);
    c.drawCircle(p, 70, Paint()..color = const Color(0xFFFFFFFF));
    c.drawCircle(p, 70, _penna(_wIn));
    c.drawPath(_star(p, 56, 24, 8, 0), _penna(_wPat));
  }
  // agrifoglio in alto
  for (final d in [-1.0, 1.0]) {
    final a = Offset(cen.dx, cen.dy - r - 60);
    final leaf = _agrifoglio(a, a + Offset(d * 380, 60), 90);
    c.drawPath(leaf, Paint()..color = const Color(0xFFFFFFFF));
    c.drawPath(leaf, _penna(_wOut));
    c.drawLine(a, a + Offset(d * 360, 58), _penna(_wPat));
  }
  for (final o in [const Offset(-40, -30), const Offset(30, -50), const Offset(0, 20)]) {
    final p = Offset(cen.dx, cen.dy - r - 60) + o;
    c.drawCircle(p, 40, Paint()..color = const Color(0xFFFFFFFF));
    c.drawCircle(p, 40, _penna(_wOut));
    c.drawCircle(p + const Offset(-12, -12), 9, _penna(_wPat));
  }
  // fiocchi di neve sullo sfondo
  for (final p in [const Offset(180, 400), Offset(s.width - 180, 420), const Offset(200, 1850), Offset(s.width - 200, 1850)]) {
    for (var k = 0; k < 6; k++) {
      c.drawPath(_snowArm(p, 90, k * math.pi / 3), _penna(_wIn));
    }
  }
}

void _ghirlandaNatale(Canvas c, Size s) {
  final cen = Offset(s.width / 2, s.height / 2 + 60);
  // anello di foglie su due giri, orientate lungo la corona
  for (final (r, n, off) in [(720.0, 26, 0.0), (560.0, 22, 0.5)]) {
    for (var i = 0; i < n; i++) {
      final a = (i + off) * 2 * math.pi / n;
      final p = _polar(cen, r, a);
      final leaf = _agrifoglio(p, _polar(p, 230, a + math.pi / 2 + (i.isEven ? 0.35 : -0.35)), 66);
      c.drawPath(leaf, Paint()..color = const Color(0xFFFFFFFF));
      c.drawPath(leaf, _penna(_wOut));
      c.drawLine(p, _polar(p, 210, a + math.pi / 2 + (i.isEven ? 0.35 : -0.35)), _penna(_wPat));
    }
  }
  for (var i = 0; i < 18; i++) {
    final a = (i + 0.5) * 2 * math.pi / 18;
    final p = _polar(cen, 560 + (i % 3) * 70.0, a);
    for (final o in [Offset.zero, const Offset(46, 20), const Offset(10, 50)]) {
      c.drawCircle(p + o, 34, Paint()..color = const Color(0xFFFFFFFF));
      c.drawCircle(p + o, 34, _penna(_wIn));
    }
  }
  // pigne
  for (final a in [0.6, 2.3, 4.0, 5.4]) {
    final p = _polar(cen, 620, a);
    final pigna = Path()..addOval(Rect.fromCenter(center: p, width: 150, height: 210));
    _motivo(c, pigna, _M.squame, s: 46, ang: a);
  }
  // fiocco e candele al centro
  _fiocco(c, Offset(cen.dx, cen.dy - 650), 260);
  for (var i = -1; i <= 1; i++) {
    final x = cen.dx + i * 200.0, h = i == 0 ? 520.0 : 400.0;
    final cand = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x - 60, cen.dy + 260 - h, 120, h), const Radius.circular(14)));
    _motivo(c, cand, i == 0 ? _M.rombi : _M.onde, s: 50);
    final fl = Path()
      ..moveTo(x, cen.dy + 260 - h - 160)
      ..quadraticBezierTo(x + 55, cen.dy + 260 - h - 60, x, cen.dy + 260 - h - 10)
      ..quadraticBezierTo(x - 55, cen.dy + 260 - h - 60, x, cen.dy + 260 - h - 160)
      ..close();
    c.drawPath(fl, _penna(_wOut));
    c.drawPath(_petal(Offset(x, cen.dy + 260 - h - 20), Offset(x, cen.dy + 260 - h - 100), 18), _penna(_wPat));
  }
  c.drawLine(Offset(cen.dx - 340, cen.dy + 262), Offset(cen.dx + 340, cen.dy + 262), _penna(_wOut));
}

void _casettaZenzero(Canvas c, Size s) {
  final w = s.width, h = s.height;
  // neve a terra
  c.drawPath(_wave(0, w, h - 230, 9, -50), _penna(_wOut));
  // casa
  final muro = Path()..addRect(Rect.fromLTWH(w * 0.2, h * 0.45, w * 0.6, h * 0.42));
  _motivo(c, muro, _M.griglia, s: 80);
  final tetto = _poly([Offset(w * 0.12, h * 0.47), Offset(w * 0.5, h * 0.16), Offset(w * 0.88, h * 0.47)]);
  _motivo(c, tetto, _M.squame, s: 90);
  // glassa a festoni sul tetto
  final gl = Path()..moveTo(w * 0.12, h * 0.47);
  for (var i = 0; i < 12; i++) {
    final x0 = w * 0.12 + i * (w * 0.76 / 12), x1 = x0 + w * 0.76 / 12;
    gl.quadraticBezierTo((x0 + x1) / 2, h * 0.47 + 60, x1, h * 0.47);
  }
  c.drawPath(gl, _penna(_wOut));
  // porta e finestre
  final porta = Path()
    ..addRRect(RRect.fromRectAndCorners(Rect.fromLTWH(w * 0.43, h * 0.66, w * 0.14, h * 0.21),
        topLeft: const Radius.circular(80), topRight: const Radius.circular(80)));
  c.drawPath(porta, Paint()..color = const Color(0xFFFFFFFF));
  _motivo(c, porta, _M.righe, s: 60);
  c.drawCircle(Offset(w * 0.54, h * 0.78), 14, _penna(_wIn));
  for (final x in [w * 0.26, w * 0.62]) {
    final f = Rect.fromLTWH(x, h * 0.55, w * 0.12, w * 0.12);
    c.drawRect(f, Paint()..color = const Color(0xFFFFFFFF));
    c.drawRect(f, _penna(_wOut));
    c.drawLine(f.topCenter, f.bottomCenter, _penna(_wIn));
    c.drawLine(f.centerLeft, f.centerRight, _penna(_wIn));
    c.drawPath(_wave(f.left - 10, f.right + 10, f.top, 4, 30), _penna(_wIn));
  }
  // caramelle e bastoncini
  for (final x in [w * 0.12, w * 0.88]) {
    final st = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x - 28, h * 0.6, 56, h * 0.28), const Radius.circular(28)));
    _motivo(c, st, _M.righe, s: 70, ang: 0.7);
    c.drawArc(Rect.fromCircle(center: Offset(x + (x < w / 2 ? 60 : -60), h * 0.6), radius: 60), math.pi, math.pi, false, _penna(_wOut));
  }
  for (var i = 0; i < 6; i++) {
    final p = Offset(w * 0.26 + i * w * 0.096, h * 0.89);
    c.drawCircle(p, 44, Paint()..color = const Color(0xFFFFFFFF));
    c.drawCircle(p, 44, _penna(_wOut));
    for (var k = 0; k < 4; k++) {
      c.drawArc(Rect.fromCircle(center: p, radius: 30), k * math.pi / 2, 1.0, false, _penna(_wPat));
    }
  }
  // camino e stelle
  final cam = Path()..addRect(Rect.fromLTWH(w * 0.66, h * 0.2, w * 0.08, h * 0.1));
  _motivo(c, cam, _M.griglia, s: 50);
  for (final p in [Offset(w * 0.15, h * 0.12), Offset(w * 0.85, h * 0.1), Offset(w * 0.5, h * 0.06)]) {
    c.drawPath(_star(p, 60, 26, 5, -math.pi / 2), _penna(_wOut));
  }
}

void _calzaBefana(Canvas c, Size s) {
  final w = s.width;
  final calza = Path()
    ..moveTo(w * 0.32, 330)
    ..lineTo(w * 0.7, 330)
    ..lineTo(w * 0.7, 1250)
    ..cubicTo(w * 0.7, 1500, w * 0.55, 1650, w * 0.3, 1640)
    ..cubicTo(w * 0.05, 1630, w * 0.04, 1380, w * 0.2, 1320)
    ..lineTo(w * 0.32, 1260)
    ..close();
  _bande(c, calza, [560, 760, 960, 1160, 1380], [_M.rombi, _M.stelle, _M.zigzag, _M.cerchi, _M.squame, _M.puntini], curva: 0, s: 70);
  // risvolto e tallone
  final ris = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.27, 200, w * 0.48, 230), const Radius.circular(40)));
  c.drawPath(ris, Paint()..color = const Color(0xFFFFFFFF));
  _motivo(c, ris, _M.pois, s: 80);
  c.drawPath(ris, _penna(_wOut));
  // dolci che spuntano
  c.drawPath(_star(Offset(w * 0.4, 130), 90, 40, 5, -math.pi / 2), _penna(_wOut));
  final bast = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.56, 0, 50, 220), const Radius.circular(25)));
  _motivo(c, bast, _M.righe, s: 60, ang: 0.7);
  c.drawCircle(Offset(w * 0.67, 120), 70, _penna(_wOut));
  _motivo(c, Path()..addOval(Rect.fromCircle(center: Offset(w * 0.67, 120), radius: 70)), _M.spirali, s: 90);
  // gancio
  c.drawArc(Rect.fromCircle(center: Offset(w * 0.73, 260), radius: 60), -math.pi / 2, math.pi * 1.2, false, _penna(_wOut));
}

void _fioccoGigante(Canvas c, Size s) {
  final cen = Offset(s.width / 2, s.height / 2);
  for (var i = 0; i < 6; i++) {
    final a = i * math.pi / 3 - math.pi / 2;
    // braccio: rombo allungato con decorazioni
    final tip = _polar(cen, 900, a);
    final arm = _poly([_polar(cen, 120, a - 0.25), _polar(cen, 560, a - 0.09), tip, _polar(cen, 560, a + 0.09), _polar(cen, 120, a + 0.25)]);
    _motivo(c, arm, i.isEven ? _M.squame : _M.zigzag, s: 46, ang: a + math.pi / 2);
    for (final f in [0.45, 0.68]) {
      final m = _polar(cen, 900 * f, a);
      for (final d in [-1.0, 1.0]) {
        final ramo = _poly([m, _polar(m, 230 * (1.1 - f), a + d * 0.75), _polar(m, 270 * (1.1 - f), a + d * 0.55)]);
        _motivo(c, ramo, _M.puntini, s: 36);
      }
    }
    c.drawCircle(_polar(cen, 760, a), 50, Paint()..color = const Color(0xFFFFFFFF));
    c.drawCircle(_polar(cen, 760, a), 50, _penna(_wOut));
    c.drawPath(_star(_polar(cen, 760, a), 38, 16, 6, a), _penna(_wPat));
    // petali tra le braccia
    c.drawPath(_petal(_polar(cen, 140, a + math.pi / 6), _polar(cen, 420, a + math.pi / 6), 60), _penna(_wOut));
  }
  final mid = Path()..addPath(_polygon(cen, 200, 6, -math.pi / 2), Offset.zero);
  _motivo(c, mid, _M.cerchi, s: 60);
  c.drawPath(_star(cen, 120, 60, 6, -math.pi / 2), _penna(_wOut));
}

void _pupazzoNeve(Canvas c, Size s) {
  final cx = s.width / 2;
  c.drawPath(_wave(0, s.width, 1880, 8, -60), _penna(_wOut));
  c.drawCircle(Offset(cx, 1500), 360, _penna(_wOut));
  c.drawCircle(Offset(cx, 950), 270, _penna(_wOut));
  c.drawCircle(Offset(cx, 520), 200, _penna(_wOut));
  for (var i = 0; i < 3; i++) {
    c.drawCircle(Offset(cx, 880 + i * 110.0), 30, _penna(_wIn));
  }
  // sciarpa
  final sc = Path()
    ..moveTo(cx - 230, 680)
    ..quadraticBezierTo(cx, 760, cx + 230, 680)
    ..lineTo(cx + 230, 760)
    ..quadraticBezierTo(cx, 840, cx - 230, 760)
    ..close();
  _motivo(c, sc, _M.rombi, s: 50);
  final coda = _poly([Offset(cx + 120, 760), Offset(cx + 230, 760), Offset(cx + 280, 1100), Offset(cx + 160, 1110)]);
  _motivo(c, coda, _M.righe, s: 60, ang: 1.57);
  // cappello
  final cap = Path()..addRect(Rect.fromLTWH(cx - 150, 180, 300, 200));
  _motivo(c, cap, _M.cerchi, s: 70);
  c.drawRect(Rect.fromLTWH(cx - 230, 370, 460, 50), _penna(_wOut));
  // viso
  c.drawCircle(Offset(cx - 70, 490), 22, _penna(_wOut));
  c.drawCircle(Offset(cx + 70, 490), 22, _penna(_wOut));
  c.drawPath(_poly([Offset(cx - 10, 530), Offset(cx + 160, 560), Offset(cx - 10, 570)]), _penna(_wOut));
  for (var i = -2; i <= 2; i++) {
    c.drawCircle(Offset(cx + i * 40.0, 630 - (2 - i.abs()) * 10.0), 12, _penna(_wIn));
  }
  // braccia
  for (final d in [-1.0, 1.0]) {
    c.drawLine(Offset(cx + d * 250, 900), Offset(cx + d * 560, 700), _penna(_wOut));
    c.drawLine(Offset(cx + d * 480, 750), Offset(cx + d * 540, 640), _penna(_wIn));
  }
  // fiocchi
  final rnd = math.Random(9);
  for (var i = 0; i < 14; i++) {
    final p = Offset(80 + rnd.nextDouble() * (s.width - 160), 80 + rnd.nextDouble() * 1500);
    if ((p - Offset(cx, 900)).distance < 650) continue;
    for (var k = 0; k < 6; k++) {
      c.drawPath(_snowArm(p, 45, k * math.pi / 3), _penna(_wPat));
    }
  }
}

// ===========================================================================
// Feste

void _fuochiArtificio(Canvas c, Size s) {
  final rnd = math.Random(11);
  final scoppi = [(const Offset(520, 480), 380.0), (const Offset(1450, 420), 330.0), (const Offset(1000, 900), 300.0), (const Offset(380, 1100), 220.0), (const Offset(1650, 1050), 240.0)];
  for (var k = 0; k < scoppi.length; k++) {
    final (p, r) = scoppi[k];
    final n = 14 + k * 2;
    for (var i = 0; i < n; i++) {
      final a = i * 2 * math.pi / n;
      c.drawPath(_petal(_polar(p, r * 0.18, a), _polar(p, r, a), r * 0.06), _penna(_wIn));
      c.drawCircle(_polar(p, r * 1.1, a), r * 0.035, _penna(_wPat));
    }
    c.drawCircle(p, r * 0.15, _penna(_wOut));
    _scallops(c, p, r * 0.55, n, r * 0.08, _penna(_wPat));
  }
  // città
  var x = 0.0;
  final sky = Path()..moveTo(0, s.height);
  while (x < s.width) {
    final bw = 90 + rnd.nextDouble() * 120, bh = 160 + rnd.nextDouble() * 260;
    sky.lineTo(x, s.height - 100 - bh);
    if (rnd.nextBool()) sky.lineTo(x + bw / 2, s.height - 100 - bh - 70);
    sky.lineTo(x + bw, s.height - 100 - bh);
    x += bw;
  }
  sky
    ..lineTo(s.width, s.height)
    ..close();
  _motivo(c, sky, _M.griglia, s: 54);
  c.drawPath(_wave(0, s.width, s.height - 60, 12, 20), _penna(_wIn));
  for (var i = 0; i < 20; i++) {
    c.drawPath(_star(Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * 1250), 24, 10, 4, 0), _penna(_wPat));
  }
}

void _tortaCompleanno(Canvas c, Size s) {
  final cx = s.width / 2;
  // piatto
  c.drawOval(Rect.fromCenter(center: Offset(cx, 1760), width: 1500, height: 200), _penna(_wOut));
  // tre piani
  final piani = [(1640.0, 1250.0, 360.0), (1300.0, 950.0, 300.0), (1020.0, 650.0, 260.0)];
  for (var i = 0; i < piani.length; i++) {
    final (base, larg, alt) = piani[i];
    final p = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - larg / 2, base - alt, larg, alt), const Radius.circular(30)));
    _motivo(c, p, [_M.rombi, _M.pois, _M.zigzag][i], s: 70);
    // glassa colata
    final gl = Path()..moveTo(cx - larg / 2, base - alt);
    final n = 8 + i;
    for (var k = 0; k < n; k++) {
      final x0 = cx - larg / 2 + k * larg / n, x1 = x0 + larg / n;
      gl.quadraticBezierTo((x0 + x1) / 2, base - alt + (k.isEven ? 110 : 70), x1, base - alt);
    }
    gl
      ..lineTo(cx + larg / 2, base - alt)
      ..close();
    c.drawPath(gl, Paint()..color = const Color(0xFFFFFFFF));
    c.drawPath(gl, _penna(_wOut));
  }
  // candeline
  for (var i = -2; i <= 2; i++) {
    final x = cx + i * 110.0;
    final cand = Path()..addRect(Rect.fromLTWH(x - 24, 560, 48, 200));
    _motivo(c, cand, _M.righe, s: 40, ang: 0.7);
    c.drawPath(
        Path()
          ..moveTo(x, 450)
          ..quadraticBezierTo(x + 40, 520, x, 555)
          ..quadraticBezierTo(x - 40, 520, x, 450)
          ..close(),
        _penna(_wOut));
  }
  // palloncini
  for (final (p, m) in [(const Offset(260, 500), _M.cerchi), (const Offset(1790, 460), _M.squame), (const Offset(1620, 760), _M.stelle)]) {
    final b = Path()..addOval(Rect.fromCenter(center: p, width: 260, height: 320));
    _motivo(c, b, m, s: 56);
    c.drawPath(
        Path()
          ..moveTo(p.dx, p.dy + 160)
          ..cubicTo(p.dx - 60, p.dy + 300, p.dx + 60, p.dy + 420, p.dx, p.dy + 560),
        _penna(_wIn));
  }
  // festone
  final fest = Path()..moveTo(60, 160);
  for (var i = 0; i < 6; i++) {
    final x0 = 60 + i * (s.width - 120) / 6, x1 = x0 + (s.width - 120) / 6;
    fest.quadraticBezierTo((x0 + x1) / 2, 300, x1, 160);
  }
  c.drawPath(fest, _penna(_wOut));
  for (var i = 0; i < 12; i++) {
    final t = (i + 0.5) / 12;
    final x = 60 + t * (s.width - 120);
    final sub = (t * 6) % 1;
    final y = 160 + 140 * 4 * sub * (1 - sub) * 0.5 + 10;
    c.drawPath(_poly([Offset(x - 50, y), Offset(x + 50, y), Offset(x, y + 120)]), _penna(_wIn));
  }
}

void _cuoreValentino(Canvas c, Size s) {
  final cen = Offset(s.width / 2, s.height / 2 + 40);
  final cuore = _heart(cen, 1500);
  // pizzo intorno
  for (var i = 0; i < 40; i++) {
    final a = i * 2 * math.pi / 40;
    c.drawCircle(_polar(cen, 830, a), 60, _penna(_wIn));
    c.drawCircle(_polar(cen, 830, a), 24, _penna(_wPat));
  }
  c.drawCircle(cen, 770, _penna(_wOut));
  c.drawCircle(cen, 890, _penna(_wOut));
  c.drawCircle(cen, 760, Paint()..color = const Color(0xFFFFFFFF));
  // cuore diviso in zone con motivi diversi
  final b = cuore.getBounds();
  final zone = <Path>[
    _inter(cuore, Path()..addRect(Rect.fromLTRB(b.left, b.top, cen.dx, cen.dy - 120))),
    _inter(cuore, Path()..addRect(Rect.fromLTRB(cen.dx, b.top, b.right, cen.dy - 120))),
    _inter(cuore, Path()..addRect(Rect.fromLTRB(b.left, cen.dy - 120, cen.dx, cen.dy + 150))),
    _inter(cuore, Path()..addRect(Rect.fromLTRB(cen.dx, cen.dy - 120, b.right, cen.dy + 150))),
    _inter(cuore, Path()..addRect(Rect.fromLTRB(b.left, cen.dy + 150, b.right, b.bottom))),
  ];
  final mot = [_M.squame, _M.petali, _M.onde, _M.cerchi, _M.rombi];
  for (var i = 0; i < zone.length; i++) {
    _motivo(c, zone[i], mot[i], s: 64);
  }
  c.drawPath(cuore, _penna(_wOut));
  final piccolo = _heart(cen + const Offset(0, -40), 500);
  c.drawPath(piccolo, Paint()..color = const Color(0xFFFFFFFF));
  _motivo(c, piccolo, _M.puntini, s: 50);
  c.drawPath(piccolo, _penna(_wOut));
}

void _palloncini(Canvas c, Size s) {
  final rnd = math.Random(6);
  final mot = _M.values;
  final pos = [
    const Offset(520, 420), const Offset(900, 300), const Offset(1300, 380), const Offset(700, 700), const Offset(1100, 680),
    const Offset(1500, 700), const Offset(400, 860), const Offset(900, 1020)
  ];
  const nodo = Offset(1000, 1650);
  for (var i = 0; i < pos.length; i++) {
    final p = pos[i];
    c.drawPath(
        Path()
          ..moveTo(p.dx, p.dy + 200)
          ..quadraticBezierTo((p.dx + nodo.dx) / 2 + (rnd.nextDouble() - 0.5) * 200, (p.dy + nodo.dy) / 2, nodo.dx, nodo.dy),
        _penna(_wIn));
  }
  for (var i = 0; i < pos.length; i++) {
    final p = pos[i];
    final b = Path()
      ..moveTo(p.dx, p.dy + 200)
      ..cubicTo(p.dx - 230, p.dy + 60, p.dx - 200, p.dy - 220, p.dx, p.dy - 220)
      ..cubicTo(p.dx + 200, p.dy - 220, p.dx + 230, p.dy + 60, p.dx, p.dy + 200)
      ..close();
    c.drawPath(b, Paint()..color = const Color(0xFFFFFFFF));
    _motivo(c, b, mot[(i * 3) % mot.length], s: 58);
    c.drawPath(b, _penna(_wOut));
    c.drawPath(_poly([p + const Offset(0, 195), p + const Offset(-28, 235), p + const Offset(28, 235)]), _penna(_wIn));
    c.drawArc(Rect.fromCenter(center: p + const Offset(-80, -80), width: 90, height: 130), 3.6, 1.2, false, _penna(_wIn));
  }
  _fiocco(c, nodo, 200);
}

// ===========================================================================
// Carnevale

void _mascheraVeneziana(Canvas c, Size s) {
  final cx = s.width / 2, cy = s.height * 0.55;
  // piume
  for (var i = 0; i < 7; i++) {
    final a = -math.pi / 2 + (i - 3) * 0.22;
    final base = Offset(cx + (i - 3) * 50.0, cy - 280);
    final tip = _polar(base, 720 - (i - 3).abs() * 60.0, a);
    final piuma = _petal(base, tip, 110);
    c.drawPath(piuma, Paint()..color = const Color(0xFFFFFFFF));
    _motivo(c, piuma, i.isEven ? _M.archi : _M.righe, s: 46, ang: a + math.pi / 2);
    c.drawPath(piuma, _penna(_wOut));
    c.drawLine(base, tip, _penna(_wIn));
  }
  // maschera
  final m = Path()
    ..moveTo(cx, cy - 120)
    ..cubicTo(cx + 250, cy - 330, cx + 720, cy - 300, cx + 820, cy - 120)
    ..cubicTo(cx + 760, cy + 140, cx + 520, cy + 260, cx + 320, cy + 220)
    ..cubicTo(cx + 160, cy + 190, cx + 80, cy + 60, cx, cy + 90)
    ..cubicTo(cx - 80, cy + 60, cx - 160, cy + 190, cx - 320, cy + 220)
    ..cubicTo(cx - 520, cy + 260, cx - 760, cy + 140, cx - 820, cy - 120)
    ..cubicTo(cx - 720, cy - 300, cx - 250, cy - 330, cx, cy - 120)
    ..close();
  c.drawPath(m, Paint()..color = const Color(0xFFFFFFFF));
  final occhi = <Path>[];
  for (final d in [-1.0, 1.0]) {
    occhi.add(Path()
      ..moveTo(cx + d * 130, cy - 20)
      ..cubicTo(cx + d * 220, cy - 140, cx + d * 450, cy - 140, cx + d * 540, cy - 30)
      ..cubicTo(cx + d * 450, cy + 70, cx + d * 220, cy + 70, cx + d * 130, cy - 20)
      ..close());
  }
  var corpo = m;
  for (final o in occhi) {
    corpo = _meno(corpo, o);
  }
  final b = m.getBounds();
  final sx = _inter(corpo, Path()..addRect(Rect.fromLTRB(b.left, b.top, cx, b.bottom)));
  final dx = _inter(corpo, Path()..addRect(Rect.fromLTRB(cx, b.top, b.right, b.bottom)));
  _motivo(c, sx, _M.rombi, s: 70);
  _motivo(c, dx, _M.spirali, s: 70);
  for (final o in occhi) {
    c.drawPath(o.shift(Offset.zero), _penna(_wOut));
    final bordo = Path.combine(PathOperation.difference, Path()..addPath(o, Offset.zero), Path()..addPath(o.transform(_scalaAttorno(o.getBounds().center, 0.8)), Offset.zero));
    c.drawPath(bordo, _penna(_wIn));
  }
  c.drawPath(m, _penna(_wOut));
  // gemma centrale e nastri
  c.drawPath(_polygon(Offset(cx, cy - 170), 70, 4, 0), Paint()..color = const Color(0xFFFFFFFF));
  c.drawPath(_polygon(Offset(cx, cy - 170), 70, 4, 0), _penna(_wOut));
  c.drawPath(_polygon(Offset(cx, cy - 170), 36, 4, 0), _penna(_wIn));
  for (final d in [-1.0, 1.0]) {
    final n = Path()
      ..moveTo(cx + d * 810, cy - 100)
      ..cubicTo(cx + d * 900, cy + 200, cx + d * 720, cy + 450, cx + d * 860, cy + 760)
      ..lineTo(cx + d * 920, cy + 740)
      ..cubicTo(cx + d * 790, cy + 440, cx + d * 960, cy + 200, cx + d * 860, cy - 120)
      ..close();
    _motivo(c, n, _M.puntini, s: 40);
  }
  // coriandoli
  final rnd = math.Random(2);
  for (var i = 0; i < 30; i++) {
    final p = Offset(rnd.nextDouble() * s.width, cy + 350 + rnd.nextDouble() * (s.height - cy - 400));
    if (rnd.nextBool()) {
      c.drawCircle(p, 22, _penna(_wPat));
    } else {
      c.drawPath(_star(p, 30, 13, 5, rnd.nextDouble()), _penna(_wPat));
    }
  }
}

Float64List _scalaAttorno(Offset c, double k) =>
    Float64List.fromList([k, 0, 0, 0, 0, k, 0, 0, 0, 0, 1, 0, c.dx * (1 - k), c.dy * (1 - k), 0, 1]);

void _cappelloGiullare(Canvas c, Size s) {
  final cx = s.width / 2;
  // tre punte con sonagli
  final punte = [(-1.0, const Offset(250, 420)), (0.0, const Offset(1024, 160)), (1.0, const Offset(1800, 420))];
  for (var i = 0; i < punte.length; i++) {
    final (d, tip) = punte[i];
    final base0 = Offset(cx - 420 + (d + 1) * 280, 1150), base1 = Offset(cx - 140 + (d + 1) * 280, 1150);
    final p = Path()
      ..moveTo(base0.dx, base0.dy)
      ..quadraticBezierTo((base0.dx + tip.dx) / 2 - 120, (base0.dy + tip.dy) / 2, tip.dx, tip.dy)
      ..quadraticBezierTo((base1.dx + tip.dx) / 2 + 120, (base1.dy + tip.dy) / 2 + 100, base1.dx, base1.dy)
      ..close();
    _motivo(c, p, i == 1 ? _M.rombi : (i == 0 ? _M.zigzag : _M.pois), s: 80);
    c.drawCircle(tip, 80, Paint()..color = const Color(0xFFFFFFFF));
    _motivo(c, Path()..addOval(Rect.fromCircle(center: tip, radius: 80)), _M.righe, s: 30);
    c.drawLine(tip + const Offset(-40, 40), tip + const Offset(40, 40), _penna(_wIn));
  }
  // fascia
  final f = Path()
    ..moveTo(cx - 600, 1130)
    ..quadraticBezierTo(cx, 1060, cx + 600, 1130)
    ..lineTo(cx + 600, 1330)
    ..quadraticBezierTo(cx, 1260, cx - 600, 1330)
    ..close();
  _motivo(c, f, _M.cerchi, s: 70);
  // colletto a punte
  final col = Path()..moveTo(cx - 650, 1330);
  for (var i = 0; i < 8; i++) {
    final x0 = cx - 650 + i * 1300 / 8, x1 = x0 + 1300 / 8;
    col
      ..lineTo((x0 + x1) / 2, 1700 + (i.isEven ? 0 : -80))
      ..lineTo(x1, 1330);
  }
  col.close();
  _bande(c, col, [1480], [_M.squame, _M.archi], s: 60);
  for (var i = 0; i < 8; i++) {
    final x = cx - 650 + (i + 0.5) * 1300 / 8;
    c.drawCircle(Offset(x, 1700 + (i.isEven ? 30 : -50)), 40, _penna(_wOut));
  }
}

void _coriandoli(Canvas c, Size s) {
  final rnd = math.Random(8);
  // stelle filanti: nastri ondulati che si arricciano
  for (var i = 0; i < 6; i++) {
    final y0 = 160 + i * 230.0;
    final amp = 60 + rnd.nextDouble() * 60, per = 260 + rnd.nextDouble() * 160, ph = rnd.nextDouble() * 6;
    final w = 34 + rnd.nextDouble() * 16;
    final top = Path(), bot = Path();
    for (var x = -40.0; x <= s.width + 40; x += 12) {
      final y = y0 + math.sin(x / per * 2 * math.pi + ph) * amp;
      if (x == -40) {
        top.moveTo(x, y);
        bot.moveTo(x, y + w);
      } else {
        top.lineTo(x, y);
        bot.lineTo(x, y + w);
      }
    }
    c.drawPath(top, _penna(_wIn));
    c.drawPath(bot, _penna(_wIn));
  }
  // grandi coriandoli e maschere piccole
  for (var i = 0; i < 26; i++) {
    final p = Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * s.height);
    final r = 50 + rnd.nextDouble() * 70;
    final z = switch (i % 4) {
      0 => Path()..addOval(Rect.fromCircle(center: p, radius: r)),
      1 => _star(p, r * 1.2, r * 0.55, 5, rnd.nextDouble()),
      2 => _polygon(p, r, 4, rnd.nextDouble()),
      _ => _heart(p, r * 2.2),
    };
    c.drawPath(z, Paint()..color = const Color(0xFFFFFFFF));
    _motivo(c, z, _M.values[i % _M.values.length], s: r * 0.6);
    c.drawPath(z, _penna(_wOut));
  }
}

// ===========================================================================
// Pasqua e primavera

void _uovoDecorato(Canvas c, Size s) {
  final cen = Offset(s.width / 2, s.height / 2 + 40);
  const w = 1100.0, h = 1500.0;
  final uovo = Path()
    ..moveTo(cen.dx, cen.dy - h / 2)
    ..cubicTo(cen.dx + w * 0.62, cen.dy - h / 2, cen.dx + w * 0.56, cen.dy + h / 2, cen.dx, cen.dy + h / 2)
    ..cubicTo(cen.dx - w * 0.56, cen.dy + h / 2, cen.dx - w * 0.62, cen.dy - h / 2, cen.dx, cen.dy - h / 2)
    ..close();
  _bande(c, uovo, [cen.dy - 520, cen.dy - 330, cen.dy - 160, cen.dy + 160, cen.dy + 330, cen.dy + 520],
      [_M.puntini, _M.zigzag, _M.squame, _M.foglie, _M.squame, _M.zigzag, _M.puntini], curva: 50, s: 60);
  // medaglione centrale con fiore
  c.drawCircle(cen, 230, Paint()..color = const Color(0xFFFFFFFF));
  c.drawCircle(cen, 230, _penna(_wOut));
  for (var k = 0; k < 8; k++) {
    c.drawPath(_roundPetal(cen, _polar(cen, 190, k * math.pi / 4), 60), _penna(_wIn));
  }
  c.drawCircle(cen, 50, _penna(_wOut));
  // erba e fiorellini
  c.drawPath(_wave(0, s.width, s.height - 170, 16, 70), _penna(_wOut));
  for (var i = 0; i < 7; i++) {
    final p = Offset(150 + i * 290.0, s.height - 100);
    for (var k = 0; k < 5; k++) {
      c.drawPath(_roundPetal(p, _polar(p, 50, k * 2 * math.pi / 5 - math.pi / 2), 22), _penna(_wIn));
    }
    c.drawCircle(p, 14, _penna(_wPat));
  }
}

void _colomba(Canvas c, Size s) {
  final cx = s.width / 2, cy = s.height / 2;
  // ali
  for (final d in [-1.0, 1.0]) {
    final ala = Path()
      ..moveTo(cx + d * 80, cy - 40)
      ..cubicTo(cx + d * 300, cy - 600, cx + d * 760, cy - 760, cx + d * 920, cy - 640)
      ..cubicTo(cx + d * 820, cy - 420, cx + d * 650, cy - 160, cx + d * 180, cy + 80)
      ..close();
    _bande(c, ala, [cy - 520, cy - 380, cy - 230, cy - 90], [_M.squame, _M.archi, _M.squame, _M.foglie, _M.righe], curva: -60, s: 56);
  }
  // corpo
  final corpo = Path()
    ..moveTo(cx - 460, cy - 60)
    ..cubicTo(cx - 380, cy - 210, cx - 230, cy - 170, cx - 170, cy - 110)
    ..cubicTo(cx + 40, cy + 40, cx + 380, cy + 40, cx + 560, cy + 60)
    ..lineTo(cx + 800, cy - 20)
    ..lineTo(cx + 760, cy + 120)
    ..lineTo(cx + 820, cy + 260)
    ..lineTo(cx + 540, cy + 200)
    ..cubicTo(cx + 260, cy + 300, cx - 120, cy + 260, cx - 300, cy + 60)
    ..lineTo(cx - 480, cy - 10)
    ..close();
  c.drawPath(corpo, Paint()..color = const Color(0xFFFFFFFF));
  _motivo(c, corpo, _M.squame, s: 54);
  c.drawPath(corpo, _penna(_wOut));
  c.drawCircle(Offset(cx - 330, cy - 80), 26, _penna(_wOut));
  c.drawPath(_poly([Offset(cx - 470, cy - 60), Offset(cx - 560, cy - 30), Offset(cx - 470, cy - 10)]), _penna(_wOut));
  // ramoscello d'ulivo
  final ramo = Path()
    ..moveTo(cx - 560, cy - 30)
    ..quadraticBezierTo(cx - 800, cy + 120, cx - 900, cy + 400);
  c.drawPath(ramo, _penna(_wOut));
  for (var i = 0; i < 6; i++) {
    final t = 0.15 + i * 0.14;
    final p = Offset(cx - 560 - 340 * t, cy - 30 + 430 * t * t + 30 * t);
    final d = i.isEven ? -1.0 : 1.0;
    final leaf = _petal(p, p + Offset(d * 130, 90), 34);
    _motivo(c, leaf, _M.righe, s: 24, ang: 0.6);
  }
  // raggi di sole
  for (var i = 0; i < 16; i++) {
    final a = i * math.pi / 8;
    c.drawLine(_polar(Offset(cx, cy), 1050, a), _polar(Offset(cx, cy), 1350, a), _penna(_wIn));
  }
}

void _farfallaZentangle(Canvas c, Size s) {
  final cx = s.width / 2, cy = s.height / 2;
  for (final dir in [-1.0, 1.0]) {
    final up = Path()
      ..moveTo(cx + dir * 30, cy - 60)
      ..cubicTo(cx + dir * 250, cy - 650, cx + dir * 880, cy - 700, cx + dir * 860, cy - 330)
      ..cubicTo(cx + dir * 840, cy - 80, cx + dir * 400, cy + 20, cx + dir * 30, cy + 10)
      ..close();
    final low = Path()
      ..moveTo(cx + dir * 30, cy + 30)
      ..cubicTo(cx + dir * 450, cy + 40, cx + dir * 760, cy + 300, cx + dir * 600, cy + 560)
      ..cubicTo(cx + dir * 450, cy + 760, cx + dir * 150, cy + 500, cx + dir * 25, cy + 200)
      ..close();
    // zone concentriche delle ali
    for (final (ala, cc) in [(up, Offset(cx + dir * 560, cy - 340)), (low, Offset(cx + dir * 400, cy + 330))]) {
      final outer = ala;
      final mid = _inter(ala, Path()..addOval(Rect.fromCircle(center: cc, radius: 330)));
      final core = _inter(ala, Path()..addOval(Rect.fromCircle(center: cc, radius: 160)));
      _motivo(c, _meno(outer, mid), _M.squame, s: 60, bordo: false);
      _motivo(c, _meno(mid, core), _M.petali, s: 66, bordo: false);
      _motivo(c, core, _M.cerchi, s: 64, bordo: false);
      c.drawPath(mid, _penna(_wIn));
      c.drawPath(core, _penna(_wIn));
      c.drawPath(outer, _penna(_wOut));
    }
    final ant = Path()
      ..moveTo(cx + dir * 10, cy - 300)
      ..quadraticBezierTo(cx + dir * 60, cy - 520, cx + dir * 200, cy - 620);
    c.drawPath(ant, _penna(_wOut));
    c.drawCircle(Offset(cx + dir * 215, cy - 635), 26, _penna(_wOut));
  }
  final corpo = Path()..addOval(Rect.fromCenter(center: Offset(cx, cy + 80), width: 90, height: 560));
  _motivo(c, corpo, _M.righe, s: 40, ang: math.pi / 2);
  c.drawCircle(Offset(cx, cy - 250), 60, Paint()..color = const Color(0xFFFFFFFF));
  c.drawCircle(Offset(cx, cy - 250), 60, _penna(_wOut));
}

void _ghirlandaFiori(Canvas c, Size s) {
  final cen = Offset(s.width / 2, s.height / 2);
  // foglie lungo l'anello
  for (var i = 0; i < 28; i++) {
    final a = i * 2 * math.pi / 28;
    final p = _polar(cen, 700, a);
    final leaf = _petal(p, _polar(p, 230, a + (i.isEven ? 0.9 : -0.9)), 60);
    c.drawPath(leaf, Paint()..color = const Color(0xFFFFFFFF));
    _motivo(c, leaf, _M.righe, s: 26, ang: a);
    c.drawPath(leaf, _penna(_wOut));
  }
  // fiori grandi
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4;
    final p = _polar(cen, 700, a);
    final n = i.isEven ? 8 : 6;
    for (var k = 0; k < n; k++) {
      final pet = _roundPetal(p, _polar(p, 150, k * 2 * math.pi / n), 62);
      c.drawPath(pet, Paint()..color = const Color(0xFFFFFFFF));
      _motivo(c, pet, i.isEven ? _M.archi : _M.puntini, s: 34, ang: k * 2 * math.pi / n);
      c.drawPath(pet, _penna(_wOut));
    }
    c.drawCircle(p, 50, Paint()..color = const Color(0xFFFFFFFF));
    _motivo(c, Path()..addOval(Rect.fromCircle(center: p, radius: 50)), _M.puntini, s: 30);
  }
  // bacche e boccioli
  for (var i = 0; i < 8; i++) {
    final a = (i + 0.5) * math.pi / 4;
    for (final r in [610.0, 790.0]) {
      final p = _polar(cen, r, a);
      c.drawCircle(p, 38, Paint()..color = const Color(0xFFFFFFFF));
      c.drawCircle(p, 38, _penna(_wOut));
      c.drawPath(_petal(p, _polar(p, 34, a), 10), _penna(_wPat));
    }
  }
  // centro libero: mandala leggero
  for (var k = 0; k < 12; k++) {
    c.drawPath(_petal(_polar(cen, 80, k * math.pi / 6), _polar(cen, 380, k * math.pi / 6), 70), _penna(_wIn));
  }
  c.drawCircle(cen, 80, _penna(_wOut));
  c.drawCircle(cen, 420, _penna(_wIn));
}

// ===========================================================================
// Estate

void _fondaleMarino(Canvas c, Size s) {
  final w = s.width, h = s.height;
  // fondale
  final sabbia = Path()
    ..moveTo(0, h - 260)
    ..quadraticBezierTo(w * 0.3, h - 360, w * 0.6, h - 250)
    ..quadraticBezierTo(w * 0.85, h - 170, w, h - 280)
    ..lineTo(w, h)
    ..lineTo(0, h)
    ..close();
  _motivo(c, sabbia, _M.puntini, s: 46);
  // alghe
  for (final x in [120.0, 260.0, 1750.0, 1880.0, 980.0]) {
    final alga = Path()
      ..moveTo(x - 30, h - 240)
      ..cubicTo(x - 120, h - 520, x + 80, h - 700, x - 20, h - 1000)
      ..cubicTo(x + 120, h - 720, x - 40, h - 500, x + 40, h - 240)
      ..close();
    _motivo(c, alga, _M.foglie, s: 50, ang: 1.4);
  }
  // corallo
  void ramo(Offset a, double ang, double l, int d) {
    if (d == 0) return;
    final b = _polar(a, l, ang);
    c.drawLine(a, b, _penna(d * 2.0 + 2));
    c.drawCircle(b, 10.0 + d * 2, _penna(_wPat));
    ramo(b, ang - 0.45, l * 0.72, d - 1);
    ramo(b, ang + 0.4, l * 0.7, d - 1);
  }
  ramo(Offset(w * 0.68, h - 230), -math.pi / 2, 210, 5);
  // pesci decorati
  final pesci = [(Offset(w * 0.32, h * 0.33), 1.0, 1.0), (Offset(w * 0.72, h * 0.22), -1.0, 0.7), (Offset(w * 0.45, h * 0.62), -1.0, 0.85)];
  for (var i = 0; i < pesci.length; i++) {
    final (p, d, k) = pesci[i];
    final corpo = Path()
      ..moveTo(p.dx - d * 300 * k, p.dy)
      ..cubicTo(p.dx - d * 150 * k, p.dy - 230 * k, p.dx + d * 200 * k, p.dy - 220 * k, p.dx + d * 280 * k, p.dy)
      ..cubicTo(p.dx + d * 200 * k, p.dy + 220 * k, p.dx - d * 150 * k, p.dy + 230 * k, p.dx - d * 300 * k, p.dy)
      ..close();
    final coda = _poly([p + Offset(d * 260 * k, 0), p + Offset(d * 460 * k, -170 * k), p + Offset(d * 420 * k, 0), p + Offset(d * 460 * k, 170 * k)]);
    _motivo(c, coda, _M.righe, s: 44, ang: 0.0);
    c.drawPath(corpo, Paint()..color = const Color(0xFFFFFFFF));
    _bande(c, corpo, [p.dy - 60 * k, p.dy + 60 * k], [_M.squame, _M.zigzag, _M.squame], s: 46 * k);
    final testa = _inter(corpo, Path()..addRect(Rect.fromCenter(center: p - Offset(d * 220 * k, 0), width: 180 * k, height: 600)));
    c.drawPath(testa, Paint()..color = const Color(0xFFFFFFFF));
    c.drawPath(testa, _penna(_wIn));
    c.drawCircle(p - Offset(d * 210 * k, 40 * k), 30 * k, _penna(_wOut));
    c.drawPath(corpo, _penna(_wOut));
  }
  // conchiglia, stella, bolle
  final st = _star(Offset(w * 0.2, h - 150), 130, 60, 5, -math.pi / 2);
  _motivo(c, st, _M.puntini, s: 30);
  for (var i = 0; i < 16; i++) {
    c.drawCircle(Offset(w * 0.15 + (i * 137) % (w * 0.7), 80 + (i * 211) % (h * 0.5)), 16.0 + (i % 4) * 10, _penna(_wIn));
  }
}

void _conchiglie(Canvas c, Size s) {
  final w = s.width;
  // conchiglia a ventaglio grande
  final o = Offset(w * 0.5, 900);
  final fan = Path()..moveTo(o.dx, o.dy);
  const n = 9;
  for (var i = 0; i <= n; i++) {
    final a = math.pi + 0.35 + i * (math.pi - 0.7) / n;
    final p = _polar(o, 560, a);
    if (i == 0) {
      fan.lineTo(p.dx, p.dy);
    } else {
      final mid = _polar(o, 620, (a + math.pi + 0.35 + (i - 1) * (math.pi - 0.7) / n) / 2);
      fan.quadraticBezierTo(mid.dx, mid.dy, p.dx, p.dy);
    }
  }
  fan.close();
  for (var i = 0; i < n; i++) {
    final a0 = math.pi + 0.35 + i * (math.pi - 0.7) / n, a1 = a0 + (math.pi - 0.7) / n;
    final spicchio = _inter(fan, _poly([o, _polar(o, 800, a0), _polar(o, 800, a1)]));
    _motivo(c, spicchio, i.isEven ? _M.archi : _M.puntini, s: 40, ang: (a0 + a1) / 2);
  }
  c.drawPath(fan, _penna(_wOut));
  c.drawPath(_poly([o + const Offset(-100, -20), o + const Offset(100, -20), o + const Offset(70, 90), o + const Offset(-70, 90)]), _penna(_wOut));
  // conchiglia a spirale
  final cs = Offset(w * 0.28, 1400);
  final spir = Path();
  for (var t = 0.0; t <= 4 * math.pi; t += 0.05) {
    final q = _polar(cs, 15 + t * 19, t);
    if (t == 0) {
      spir.moveTo(q.dx, q.dy);
    } else {
      spir.lineTo(q.dx, q.dy);
    }
  }
  final guscio = Path()..addOval(Rect.fromCircle(center: cs, radius: 260));
  _motivo(c, guscio, _M.onde, s: 44);
  c.drawPath(spir, _penna(_wOut));
  // stella marina
  final st = _star(Offset(w * 0.73, 1400), 280, 120, 5, -math.pi / 2);
  _motivo(c, st, _M.pois, s: 46);
  // sabbia e piccole conchiglie
  c.drawPath(_wave(0, w, 1750, 10, 40), _penna(_wOut));
  for (var i = 0; i < 10; i++) {
    final p = Offset(100 + i * 190.0, 1860);
    c.drawPath(_petal(p - const Offset(40, 0), p + const Offset(40, 0), 30), _penna(_wIn));
  }
}

void _soleZentangle(Canvas c, Size s) {
  final cen = Offset(s.width / 2, s.height / 2);
  for (var i = 0; i < 16; i++) {
    final a = i * math.pi / 8;
    final ray = i.isEven ? _petal(_polar(cen, 430, a), _polar(cen, 930, a), 110) : _poly([_polar(cen, 430, a - 0.12), _polar(cen, 800, a), _polar(cen, 430, a + 0.12)]);
    _motivo(c, ray, i.isEven ? _M.zigzag : _M.puntini, s: 44, ang: a);
  }
  _scallops(c, cen, 430, 24, 40, _penna(_wOut));
  final disco = Path()..addOval(Rect.fromCircle(center: cen, radius: 420));
  _bande(c, disco, [cen.dy - 250, cen.dy - 110, cen.dy + 110, cen.dy + 250], [_M.squame, _M.onde, _M.cerchi, _M.onde, _M.squame], curva: 0, s: 54);
  // viso sorridente al centro
  c.drawCircle(cen, 190, Paint()..color = const Color(0xFFFFFFFF));
  c.drawCircle(cen, 190, _penna(_wOut));
  for (final d in [-1.0, 1.0]) {
    c.drawArc(Rect.fromCenter(center: cen + Offset(d * 70, -40), width: 70, height: 50), math.pi, math.pi, false, _penna(_wOut));
  }
  c.drawArc(Rect.fromCenter(center: cen + const Offset(0, 40), width: 180, height: 120), 0.2, math.pi - 0.4, false, _penna(_wOut));
}

void _mongolfiere(Canvas c, Size s) {
  final items = [(const Offset(560, 640), 1.0), (const Offset(1420, 480), 0.85), (const Offset(1150, 1250), 0.6), (const Offset(380, 1450), 0.45)];
  // nuvole
  for (final p in [const Offset(1650, 1050), const Offset(300, 250), const Offset(1000, 200)]) {
    final cl = Path()
      ..addOval(Rect.fromCenter(center: p, width: 340, height: 140))
      ..addOval(Rect.fromCenter(center: p + const Offset(-100, -50), width: 200, height: 150))
      ..addOval(Rect.fromCenter(center: p + const Offset(70, -70), width: 220, height: 170));
    c.drawPath(cl, _penna(_wIn));
  }
  for (var i = 0; i < items.length; i++) {
    final (p, k) = items[i];
    final pallone = Path()
      ..moveTo(p.dx, p.dy + 420 * k)
      ..cubicTo(p.dx - 250 * k, p.dy + 250 * k, p.dx - 460 * k, p.dy - 60 * k, p.dx - 380 * k, p.dy - 300 * k)
      ..cubicTo(p.dx - 280 * k, p.dy - 560 * k, p.dx + 280 * k, p.dy - 560 * k, p.dx + 380 * k, p.dy - 300 * k)
      ..cubicTo(p.dx + 460 * k, p.dy - 60 * k, p.dx + 250 * k, p.dy + 250 * k, p.dx, p.dy + 420 * k)
      ..close();
    // spicchi verticali
    final b = pallone.getBounds();
    const n = 6;
    for (var j = 0; j < n; j++) {
      final x0 = b.left + j * b.width / n, x1 = x0 + b.width / n;
      final z = _inter(pallone, Path()..addRect(Rect.fromLTRB(x0, b.top, x1, b.bottom)));
      _motivo(c, z, [_M.zigzag, _M.pois, _M.squame, _M.righe, _M.stelle, _M.onde][(j + i) % 6], s: 50 * k + 10, bordo: false);
      if (j > 0) {
        c.save();
        c.clipPath(pallone);
        c.drawPath(
            Path()
              ..moveTo(p.dx, b.top)
              ..quadraticBezierTo(x0, p.dy, p.dx, b.bottom),
            _penna(_wIn));
        c.restore();
      }
    }
    c.drawPath(pallone, _penna(_wOut));
    // cesta
    final cesta = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: p + Offset(0, 620 * k), width: 220 * k, height: 150 * k), Radius.circular(16 * k)));
    _motivo(c, cesta, _M.griglia, s: 46 * k + 6);
    for (final d in [-1.0, 1.0]) {
      c.drawLine(p + Offset(d * 70 * k, 420 * k), p + Offset(d * 100 * k, 545 * k), _penna(_wIn));
    }
  }
}

// ===========================================================================
// Halloween e autunno

void _zuccaIntagliata(Canvas c, Size s) {
  final cen = Offset(s.width / 2, s.height * 0.58);
  const w = 820.0, h = 620.0;
  // spicchi
  final spicchi = <Path>[];
  for (var k = -2; k <= 2; k++) {
    spicchi.add(_oval(cen + Offset(k * w * 0.33, 0), w * (k == 0 ? 0.42 : 0.38), h));
  }
  final mot = [_M.onde, _M.squame, _M.foglie, _M.squame, _M.onde];
  for (final i in [0, 4, 1, 3, 2]) {
    final z = spicchi[i];
    c.drawPath(z, Paint()..color = const Color(0xFFFFFFFF));
    _motivo(c, z, mot[i], s: 60, ang: 1.57);
    c.drawPath(z, _penna(_wOut));
  }
  // viso intagliato
  final viso = <Path>[
    _poly([cen + const Offset(-330, -200), cen + const Offset(-110, -60), cen + const Offset(-330, -30)]),
    _poly([cen + const Offset(330, -200), cen + const Offset(110, -60), cen + const Offset(330, -30)]),
    _poly([cen + const Offset(-60, 10), cen + const Offset(60, 10), cen + const Offset(0, 110)]),
    Path()
      ..moveTo(cen.dx - 400, cen.dy + 170)
      ..lineTo(cen.dx - 280, cen.dy + 230)
      ..lineTo(cen.dx - 220, cen.dy + 170)
      ..lineTo(cen.dx - 120, cen.dy + 250)
      ..lineTo(cen.dx - 40, cen.dy + 170)
      ..lineTo(cen.dx + 40, cen.dy + 250)
      ..lineTo(cen.dx + 120, cen.dy + 170)
      ..lineTo(cen.dx + 220, cen.dy + 250)
      ..lineTo(cen.dx + 280, cen.dy + 170)
      ..lineTo(cen.dx + 400, cen.dy + 170)
      ..quadraticBezierTo(cen.dx, cen.dy + 520, cen.dx - 400, cen.dy + 170)
      ..close(),
  ];
  for (final v in viso) {
    c.drawPath(v, Paint()..color = const Color(0xFFFFFFFF));
    _motivo(c, v, _M.stelle, s: 40);
    c.drawPath(v, _penna(_wOut));
  }
  // picciolo, foglia e viticcio
  final pic = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: cen - const Offset(0, h + 60), width: 110, height: 200), const Radius.circular(30)));
  _motivo(c, pic, _M.righe, s: 36);
  final foglia = _maple(cen - const Offset(-220, h + 90), 200, 0.9);
  _motivo(c, foglia, _M.foglie, s: 46);
  c.drawPath(
      Path()
        ..moveTo(cen.dx - 40, cen.dy - h - 120)
        ..cubicTo(cen.dx - 300, cen.dy - h - 300, cen.dx - 500, cen.dy - h - 60, cen.dx - 380, cen.dy - h - 10)
        ..cubicTo(cen.dx - 300, cen.dy - h + 40, cen.dx - 250, cen.dy - h - 120, cen.dx - 320, cen.dy - h - 120),
      _penna(_wIn));
  // ragnatela nell'angolo e luna
  final ang = const Offset(0, 0);
  for (var i = 0; i <= 6; i++) {
    c.drawLine(ang, _polar(ang, 520, i * math.pi / 12), _penna(_wIn));
  }
  for (var r = 100.0; r < 520; r += 100) {
    final p = Path();
    for (var i = 0; i < 6; i++) {
      final a = _polar(ang, r, i * math.pi / 12), b = _polar(ang, r, (i + 1) * math.pi / 12), m = _polar(ang, r * 0.88, (i + 0.5) * math.pi / 12);
      if (i == 0) p.moveTo(a.dx, a.dy);
      p.quadraticBezierTo(m.dx, m.dy, b.dx, b.dy);
    }
    c.drawPath(p, _penna(_wPat));
  }
  c.drawCircle(Offset(s.width - 260, 260), 170, _penna(_wOut));
  _motivo(c, Path()..addOval(Rect.fromCircle(center: Offset(s.width - 260, 260), radius: 170)), _M.cerchi, s: 70);
}

void _ragnatela(Canvas c, Size s) {
  final cen = Offset(s.width / 2, s.height / 2 - 60);
  const n = 16;
  final raggi = [for (var i = 0; i < n; i++) i * 2 * math.pi / n];
  for (final a in raggi) {
    c.drawLine(cen, _polar(cen, 1100, a), _penna(_wIn));
  }
  for (var r = 120.0; r < 1000; r += 95) {
    final p = Path();
    for (var i = 0; i < n; i++) {
      final a = _polar(cen, r, raggi[i]), b = _polar(cen, r, raggi[(i + 1) % n]);
      final m = _polar(cen, r * 0.9, raggi[i] + math.pi / n);
      if (i == 0) p.moveTo(a.dx, a.dy);
      p.quadraticBezierTo(m.dx, m.dy, b.dx, b.dy);
    }
    c.drawPath(p, _penna(_wIn));
  }
  // ragno appeso
  final rp = Offset(cen.dx + 260, cen.dy + 420);
  c.drawLine(Offset(rp.dx, cen.dy), rp - const Offset(0, 80), _penna(_wIn));
  for (final d in [-1.0, 1.0]) {
    for (var k = 0; k < 4; k++) {
      final a = (d > 0 ? 0.0 : math.pi) + d * (-0.9 + k * 0.5);
      final g = _polar(rp, 130, a);
      c.drawPath(
          Path()
            ..moveTo(rp.dx, rp.dy)
            ..quadraticBezierTo(g.dx, g.dy - 80, _polar(g, 90, a + d * 0.8).dx, _polar(g, 90, a + d * 0.8).dy + 60),
          _penna(_wOut));
    }
  }
  final corpo = Path()..addOval(Rect.fromCenter(center: rp + const Offset(0, 40), width: 170, height: 210));
  _motivo(c, corpo, _M.rombi, s: 34);
  c.drawCircle(rp - const Offset(0, 80), 60, Paint()..color = const Color(0xFFFFFFFF));
  c.drawCircle(rp - const Offset(0, 80), 60, _penna(_wOut));
  c.drawCircle(rp - const Offset(22, 90), 14, _penna(_wIn));
  c.drawCircle(rp - const Offset(-22, 90), 14, _penna(_wIn));
  // pipistrelli
  for (final p in [Offset(s.width * 0.2, s.height * 0.86), Offset(s.width * 0.8, s.height * 0.88), Offset(s.width * 0.16, s.height * 0.12)]) {
    final bat = Path()
      ..moveTo(p.dx, p.dy)
      ..quadraticBezierTo(p.dx - 80, p.dy - 90, p.dx - 220, p.dy - 50)
      ..quadraticBezierTo(p.dx - 160, p.dy - 10, p.dx - 170, p.dy + 40)
      ..quadraticBezierTo(p.dx - 90, p.dy, p.dx, p.dy + 50)
      ..quadraticBezierTo(p.dx + 90, p.dy, p.dx + 170, p.dy + 40)
      ..quadraticBezierTo(p.dx + 160, p.dy - 10, p.dx + 220, p.dy - 50)
      ..quadraticBezierTo(p.dx + 80, p.dy - 90, p.dx, p.dy)
      ..close();
    _motivo(c, bat, _M.righe, s: 30, ang: 0.5);
  }
}

void _fogliaZentangle(Canvas c, Size s) {
  final cen = Offset(s.width / 2, s.height / 2 + 60);
  final leaf = _maple(cen, 900, 0);
  // vene che dividono la foglia in zone
  final vene = <Offset>[for (var k = -2; k <= 2; k++) cen + Offset(math.sin(k * 0.6), -math.cos(k * 0.6)) * 820];
  final zone = <Path>[];
  for (var i = 0; i < vene.length + 1; i++) {
    final a0 = i == 0 ? math.pi / 2 + 0.3 : -math.pi / 2 + (i - 1 - 2) * 0.6 + 0.0;
    final a1 = i == vene.length ? math.pi / 2 - 0.3 : -math.pi / 2 + (i - 2) * 0.6;
    final wedge = Path()
      ..moveTo(cen.dx, cen.dy)
      ..arcTo(Rect.fromCircle(center: cen, radius: 1400), a0 < a1 ? a0 : a0 - 2 * math.pi, (a1 - (a0 < a1 ? a0 : a0 - 2 * math.pi)), false)
      ..close();
    zone.add(_inter(leaf, wedge));
  }
  final mot = [_M.puntini, _M.squame, _M.onde, _M.spirali, _M.archi, _M.petali];
  for (var i = 0; i < zone.length; i++) {
    _motivo(c, zone[i], mot[i % mot.length], s: 62, bordo: false);
  }
  c.save();
  c.clipPath(leaf);
  for (final v in vene) {
    c.drawLine(cen, v, _penna(_wIn));
  }
  c.restore();
  c.drawPath(leaf, _penna(_wOut));
  // picciolo
  final pic = Path()
    ..moveTo(cen.dx - 18, cen.dy)
    ..quadraticBezierTo(cen.dx - 40, cen.dy + 400, cen.dx - 160, cen.dy + 700)
    ..lineTo(cen.dx - 120, cen.dy + 720)
    ..quadraticBezierTo(cen.dx + 10, cen.dy + 400, cen.dx + 18, cen.dy)
    ..close();
  c.drawPath(pic, _penna(_wOut));
}

void _funghiBosco(Canvas c, Size s) {
  final w = s.width, h = s.height;
  c.drawPath(_wave(0, w, h - 240, 14, 50), _penna(_wOut));
  final funghi = [(Offset(w * 0.32, h - 260), 1.0, _M.pois), (Offset(w * 0.66, h - 250), 0.75, _M.squame), (Offset(w * 0.86, h - 240), 0.45, _M.puntini)];
  for (final (base, k, m) in funghi) {
    final gambo = Path()
      ..moveTo(base.dx - 110 * k, base.dy)
      ..quadraticBezierTo(base.dx - 70 * k, base.dy - 300 * k, base.dx - 90 * k, base.dy - 560 * k)
      ..lineTo(base.dx + 90 * k, base.dy - 560 * k)
      ..quadraticBezierTo(base.dx + 70 * k, base.dy - 300 * k, base.dx + 110 * k, base.dy)
      ..close();
    _motivo(c, gambo, _M.righe, s: 40 * k + 12, ang: math.pi / 2);
    // anello
    final an = Path()
      ..moveTo(base.dx - 100 * k, base.dy - 420 * k)
      ..quadraticBezierTo(base.dx, base.dy - 350 * k, base.dx + 100 * k, base.dy - 420 * k)
      ..lineTo(base.dx + 120 * k, base.dy - 370 * k)
      ..quadraticBezierTo(base.dx, base.dy - 290 * k, base.dx - 120 * k, base.dy - 370 * k)
      ..close();
    c.drawPath(an, Paint()..color = const Color(0xFFFFFFFF));
    c.drawPath(an, _penna(_wOut));
    final cap = Path()
      ..moveTo(base.dx - 420 * k, base.dy - 520 * k)
      ..cubicTo(base.dx - 400 * k, base.dy - 1000 * k, base.dx + 400 * k, base.dy - 1000 * k, base.dx + 420 * k, base.dy - 520 * k)
      ..quadraticBezierTo(base.dx, base.dy - 580 * k, base.dx - 420 * k, base.dy - 520 * k)
      ..close();
    c.drawPath(cap, Paint()..color = const Color(0xFFFFFFFF));
    _motivo(c, cap, m, s: 70 * k + 20);
    c.drawPath(cap, _penna(_wOut));
  }
  // foglie cadute, ghiande, felci
  final rnd = math.Random(3);
  for (var i = 0; i < 7; i++) {
    final p = Offset(100 + i * 300.0, h - 110 + rnd.nextDouble() * 40);
    final leaf = i.isEven ? _maple(p, 90, rnd.nextDouble()) : _petal(p - const Offset(80, 20), p + const Offset(80, 20), 40);
    _motivo(c, leaf, _M.righe, s: 24, ang: rnd.nextDouble());
  }
  for (final x in [w * 0.08, w * 0.52]) {
    c.drawLine(Offset(x, h - 240), Offset(x + 40, h - 780), _penna(_wIn));
    for (var k = 0; k < 9; k++) {
      final p = Offset.lerp(Offset(x, h - 240), Offset(x + 40, h - 780), k / 9)!;
      for (final d in [-1.0, 1.0]) {
        c.drawPath(_petal(p, p + Offset(d * (140 - k * 12.0), -40), 18), _penna(_wPat));
      }
    }
  }
}

// ===========================================================================
// Animali in stile zentangle

void _gattoZentangle(Canvas c, Size s) {
  final cx = s.width / 2;
  final corpo = Path()
    ..moveTo(cx - 180, 760)
    ..cubicTo(cx - 520, 980, cx - 560, 1640, cx - 300, 1820)
    ..lineTo(cx + 300, 1820)
    ..cubicTo(cx + 560, 1640, cx + 520, 980, cx + 180, 760)
    ..close();
  final coda = Path()
    ..moveTo(cx + 300, 1800)
    ..cubicTo(cx + 680, 1820, cx + 720, 1400, cx + 560, 1180)
    ..cubicTo(cx + 520, 1120, cx + 470, 1160, cx + 500, 1220)
    ..cubicTo(cx + 610, 1420, cx + 560, 1700, cx + 300, 1720)
    ..close();
  _motivo(c, coda, _M.zigzag, s: 50, ang: 1.0);
  _bande(c, corpo, [1000, 1180, 1360, 1540, 1700], [_M.squame, _M.onde, _M.petali, _M.cerchi, _M.archi, _M.puntini], curva: 60, s: 60);
  final testa = Path()
    ..moveTo(cx - 330, 640)
    ..lineTo(cx - 360, 220)
    ..lineTo(cx - 130, 380)
    ..quadraticBezierTo(cx, 350, cx + 130, 380)
    ..lineTo(cx + 360, 220)
    ..lineTo(cx + 330, 640)
    ..cubicTo(cx + 300, 900, cx - 300, 900, cx - 330, 640)
    ..close();
  c.drawPath(testa, Paint()..color = const Color(0xFFFFFFFF));
  _motivo(c, testa, _M.puntini, s: 54);
  c.drawPath(testa, _penna(_wOut));
  for (final d in [-1.0, 1.0]) {
    final orecchio = _poly([Offset(cx + d * 320, 300), Offset(cx + d * 320, 520), Offset(cx + d * 190, 410)]);
    c.drawPath(orecchio, Paint()..color = const Color(0xFFFFFFFF));
    _motivo(c, orecchio, _M.righe, s: 30, ang: d);
    final e = Offset(cx + d * 130, 580);
    final occhio = _oval(e, 80, 60);
    c.drawPath(occhio, Paint()..color = const Color(0xFFFFFFFF));
    c.drawPath(occhio, _penna(_wOut));
    c.drawPath(_oval(e, 22, 52), _penna(_wOut));
    for (var k = -1; k <= 1; k++) {
      c.drawLine(Offset(cx + d * 110, 720 + k * 22.0), Offset(cx + d * 340, 700 + k * 50.0), _penna(_wIn));
    }
  }
  c.drawPath(_poly([Offset(cx - 40, 680), Offset(cx + 40, 680), Offset(cx, 725)]), Paint()..color = const Color(0xFFFFFFFF));
  c.drawPath(_poly([Offset(cx - 40, 680), Offset(cx + 40, 680), Offset(cx, 725)]), _penna(_wOut));
  // collare con medaglietta
  final coll = Path()
    ..moveTo(cx - 230, 820)
    ..quadraticBezierTo(cx, 900, cx + 230, 820)
    ..lineTo(cx + 220, 880)
    ..quadraticBezierTo(cx, 960, cx - 220, 880)
    ..close();
  _motivo(c, coll, _M.rombi, s: 30);
  c.drawCircle(Offset(cx, 960), 46, Paint()..color = const Color(0xFFFFFFFF));
  c.drawCircle(Offset(cx, 960), 46, _penna(_wOut));
  c.drawPath(_heart(Offset(cx, 965), 50), _penna(_wPat));
}

void _pesceZentangle(Canvas c, Size s) {
  final cy = s.height / 2;
  final corpo = Path()
    ..moveTo(260, cy)
    ..cubicTo(500, cy - 620, 1300, cy - 620, 1560, cy)
    ..cubicTo(1300, cy + 620, 500, cy + 620, 260, cy)
    ..close();
  final coda = Path()
    ..moveTo(1500, cy)
    ..cubicTo(1700, cy - 200, 1800, cy - 520, 1960, cy - 560)
    ..cubicTo(1880, cy - 200, 1880, cy + 200, 1960, cy + 560)
    ..cubicTo(1800, cy + 520, 1700, cy + 200, 1500, cy)
    ..close();
  _motivo(c, coda, _M.righe, s: 50, ang: 0.3);
  for (final d in [-1.0, 1.0]) {
    final pinna = Path()
      ..moveTo(800, cy + d * 430)
      ..quadraticBezierTo(1000, cy + d * 760, 1300, cy + d * 700)
      ..quadraticBezierTo(1150, cy + d * 560, 1200, cy + d * 380)
      ..close();
    _motivo(c, pinna, _M.onde, s: 40, ang: 1.2);
  }
  c.drawPath(corpo, Paint()..color = const Color(0xFFFFFFFF));
  // fasce verticali
  final b = corpo.getBounds();
  final xs = [b.left, 560.0, 760.0, 980.0, 1200.0, 1380.0, b.right + 10];
  final mot = [_M.puntini, _M.cerchi, _M.squame, _M.spirali, _M.squame, _M.rombi];
  for (var i = 0; i < xs.length - 1; i++) {
    final band = Path()
      ..moveTo(xs[i], b.top - 10)
      ..quadraticBezierTo(xs[i] + 80, cy, xs[i], b.bottom + 10)
      ..lineTo(xs[i + 1], b.bottom + 10)
      ..quadraticBezierTo(xs[i + 1] + 80, cy, xs[i + 1], b.top - 10)
      ..close();
    _motivo(c, _inter(corpo, band), mot[i], s: 50, bordo: false);
    if (i > 0) {
      c.save();
      c.clipPath(corpo);
      c.drawPath(
          Path()
            ..moveTo(xs[i], b.top - 10)
            ..quadraticBezierTo(xs[i] + 80, cy, xs[i], b.bottom + 10),
          _penna(_wIn));
      c.restore();
    }
  }
  c.drawPath(corpo, _penna(_wOut));
  c.drawCircle(Offset(420, cy - 60), 70, Paint()..color = const Color(0xFFFFFFFF));
  c.drawCircle(Offset(420, cy - 60), 70, _penna(_wOut));
  c.drawCircle(Offset(420, cy - 60), 28, _penna(_wOut));
  c.drawPath(
      Path()
        ..moveTo(290, cy + 60)
        ..quadraticBezierTo(340, cy + 110, 400, cy + 80),
      _penna(_wOut));
  for (var i = 0; i < 8; i++) {
    c.drawCircle(Offset(150 + (i % 3) * 40.0, cy - 250 - i * 110.0), 18.0 + i * 3, _penna(_wIn));
  }
}

void _elefante(Canvas c, Size s) {
  final w = s.width;
  final corpo = Path()
    ..moveTo(w * 0.3, 700)
    ..cubicTo(w * 0.5, 520, w * 0.85, 560, w * 0.88, 900)
    ..cubicTo(w * 0.9, 1100, w * 0.86, 1260, w * 0.84, 1320)
    ..lineTo(w * 0.84, 1700)
    ..lineTo(w * 0.72, 1700)
    ..lineTo(w * 0.72, 1380)
    ..lineTo(w * 0.52, 1380)
    ..lineTo(w * 0.52, 1700)
    ..lineTo(w * 0.4, 1700)
    ..lineTo(w * 0.4, 1300)
    ..cubicTo(w * 0.3, 1200, w * 0.26, 1000, w * 0.3, 700)
    ..close();
  _bande(c, corpo, [820, 960, 1100, 1240, 1400, 1560], [_M.squame, _M.rombi, _M.onde, _M.cerchi, _M.zigzag, _M.righe, _M.puntini], curva: 40, s: 58);
  // testa e proboscide
  final testa = Path()
    ..moveTo(w * 0.36, 620)
    ..cubicTo(w * 0.2, 560, w * 0.08, 680, w * 0.1, 900)
    ..cubicTo(w * 0.11, 1100, w * 0.12, 1350, w * 0.06, 1500)
    ..cubicTo(w * 0.04, 1580, w * 0.12, 1600, w * 0.14, 1530)
    ..cubicTo(w * 0.2, 1380, w * 0.22, 1150, w * 0.26, 1020)
    ..cubicTo(w * 0.34, 980, w * 0.4, 820, w * 0.36, 620)
    ..close();
  c.drawPath(testa, Paint()..color = const Color(0xFFFFFFFF));
  _motivo(c, testa, _M.archi, s: 48);
  c.drawPath(testa, _penna(_wOut));
  // orecchio
  final orecchio = Path()
    ..moveTo(w * 0.3, 680)
    ..cubicTo(w * 0.5, 520, w * 0.6, 900, w * 0.52, 1080)
    ..cubicTo(w * 0.44, 1180, w * 0.32, 1060, w * 0.3, 980)
    ..close();
  c.drawPath(orecchio, Paint()..color = const Color(0xFFFFFFFF));
  final oc = Offset(w * 0.43, 880);
  _motivo(c, _meno(orecchio, _oval(oc, 120, 160)), _M.petali, s: 56, bordo: false);
  _motivo(c, _inter(orecchio, _oval(oc, 120, 160)), _M.spirali, s: 56);
  c.drawPath(orecchio, _penna(_wOut));
  c.drawCircle(Offset(w * 0.2, 820), 26, _penna(_wOut));
  // zanna
  c.drawPath(
      Path()
        ..moveTo(w * 0.2, 1040)
        ..quadraticBezierTo(w * 0.24, 1180, w * 0.32, 1170)
        ..quadraticBezierTo(w * 0.26, 1120, w * 0.24, 1020)
        ..close(),
      _penna(_wOut));
  // coda
  c.drawPath(
      Path()
        ..moveTo(w * 0.88, 960)
        ..quadraticBezierTo(w * 0.95, 1100, w * 0.93, 1250),
      _penna(_wOut));
  c.drawPath(_petal(Offset(w * 0.93, 1240), Offset(w * 0.93, 1330), 22), _penna(_wOut));
  // terreno e fiori
  c.drawLine(Offset(0, 1710), Offset(w, 1710), _penna(_wOut));
  for (var i = 0; i < 6; i++) {
    final p = Offset(120 + i * 360.0, 1850);
    for (var k = 0; k < 6; k++) {
      c.drawPath(_roundPetal(p, _polar(p, 60, k * math.pi / 3), 26), _penna(_wIn));
    }
    c.drawCircle(p, 16, _penna(_wPat));
  }
}

void _gufoZentangle(Canvas c, Size s) {
  final cx = s.width / 2;
  // ramo
  final ramo = Path()
    ..moveTo(0, 1720)
    ..quadraticBezierTo(cx, 1640, s.width, 1720)
    ..lineTo(s.width, 1800)
    ..quadraticBezierTo(cx, 1730, 0, 1800)
    ..close();
  _motivo(c, ramo, _M.onde, s: 40);
  final corpo = Path()
    ..moveTo(cx - 360, 640)
    ..cubicTo(cx - 520, 1000, cx - 440, 1620, cx, 1690)
    ..cubicTo(cx + 440, 1620, cx + 520, 1000, cx + 360, 640)
    ..close();
  _bande(c, corpo, [1000, 1180, 1360, 1520], [_M.squame, _M.archi, _M.squame, _M.archi, _M.squame], curva: 80, s: 66);
  // ali
  for (final d in [-1.0, 1.0]) {
    final ala = Path()
      ..moveTo(cx + d * 340, 820)
      ..quadraticBezierTo(cx + d * 560, 1180, cx + d * 340, 1560)
      ..quadraticBezierTo(cx + d * 260, 1180, cx + d * 340, 820)
      ..close();
    c.drawPath(ala, Paint()..color = const Color(0xFFFFFFFF));
    _motivo(c, ala, _M.foglie, s: 46, ang: 1.4);
  }
  final testa = Path()
    ..moveTo(cx - 400, 760)
    ..cubicTo(cx - 460, 480, cx - 420, 320, cx - 360, 220)
    ..lineTo(cx - 220, 370)
    ..quadraticBezierTo(cx, 300, cx + 220, 370)
    ..lineTo(cx + 360, 220)
    ..cubicTo(cx + 420, 320, cx + 460, 480, cx + 400, 760)
    ..quadraticBezierTo(cx, 880, cx - 400, 760)
    ..close();
  c.drawPath(testa, Paint()..color = const Color(0xFFFFFFFF));
  _motivo(c, testa, _M.puntini, s: 50);
  c.drawPath(testa, _penna(_wOut));
  for (final d in [-1.0, 1.0]) {
    final e = Offset(cx + d * 180, 560);
    final occhio = Path()..addOval(Rect.fromCircle(center: e, radius: 170));
    c.drawPath(occhio, Paint()..color = const Color(0xFFFFFFFF));
    _motivo(c, _meno(occhio, Path()..addOval(Rect.fromCircle(center: e, radius: 105))), _M.righe, s: 30, ang: d * 0.3, bordo: false);
    c.drawPath(occhio, _penna(_wOut));
    _scallops(c, e, 170, 16, 30, _penna(_wIn));
    c.drawCircle(e, 105, _penna(_wOut));
    c.drawCircle(e, 55, _penna(_wOut));
    c.drawCircle(e + const Offset(-20, -22), 16, _penna(_wIn));
  }
  c.drawPath(_poly([Offset(cx - 50, 700), Offset(cx + 50, 700), Offset(cx, 810)]), _penna(_wOut));
  for (var k = -2; k <= 2; k++) {
    for (final d in [-1.0, 1.0]) {
      c.drawPath(_oval(Offset(cx + d * 130 + k * 40.0, 1700), 22, 44), _penna(_wOut));
    }
  }
  // luna e stelle
  final luna = _meno(Path()..addOval(Rect.fromCircle(center: const Offset(230, 230), radius: 150)),
      Path()..addOval(Rect.fromCircle(center: const Offset(300, 190), radius: 130)));
  c.drawPath(luna, _penna(_wOut));
  for (final p in [Offset(s.width - 200, 200), Offset(s.width - 150, 520), const Offset(150, 700)]) {
    c.drawPath(_star(p, 60, 26, 5, -math.pi / 2), _penna(_wOut));
  }
}
