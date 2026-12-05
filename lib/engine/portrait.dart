import 'dart:math' as math;
import 'dart:ui';

import 'lesson_core.dart';

// Ritratto frontale «da manuale», a matita, nello spazio 1000×1000.
// Proporzioni classiche: sommità 170, attaccatura 230, sopracciglia 410,
// occhi 470 (metà testa), base del naso 590, bocca 652, mento 770.
// Luce dall'alto a sinistra.

const _white = Color(0xFFFFFFFF);

/// Contorno del viso (dalle tempie al mento).
const _contourLeft = <double>[318, 360, 306, 430, 304, 500, 312, 570, 332, 632, 364, 690, 408, 736, 444, 758, 472, 769, 500, 772];
const _contourRight = <double>[682, 360, 694, 430, 696, 500, 688, 570, 668, 632, 636, 690, 592, 736, 556, 758, 528, 769, 500, 772];

/// Zona della pelle del viso, per limitare le ombre.
Path portraitFaceArea() => curvePath([
      318, 360, 306, 430, 304, 500, 312, 570, 332, 632, 364, 690, 408, 736, 444, 758, 472, 769, 500, 772, 528, 769,
      556, 758, 592, 736, 636, 690, 668, 632, 688, 570, 696, 500, 694, 430, 682, 360, 650, 270, 580, 205, 500, 190,
      420, 205, 350, 270,
    ], close: true);

Path _neckArea() => Path.combine(
      PathOperation.difference,
      polyPath([398, 700, 606, 700, 612, 800, 626, 866, 560, 920, 440, 920, 386, 866, 396, 800], close: true),
      portraitFaceArea(),
    );

// ------------------------------------------------------------------ testa

void portraitConstruction(Canvas c, LessonInk k) {
  ov(c, k.g, 500, 400, 440, 470);
  curve(c, k.g, [292, 470, 330, 660, 430, 750, 500, 772, 570, 750, 670, 660, 708, 470]);
}

void portraitContour(Canvas c, LessonInk k) {
  k.stroke(c, _contourLeft, w0: 0.6, w1: 1.8, peak: 3.0, alpha: 0.55);
  k.stroke(c, _contourRight, w0: 1.0, w1: 2.2, peak: 4.6, alpha: 0.85);
}

// ------------------------------------------------------------------ occhi

/// Un occhio in coordinate locali: angolo interno verso +x.
void _eyeLocal(Canvas c, LessonInk k) {
  final white = Path()
    ..moveTo(-50, 0)
    ..cubicTo(-36, -20, -6, -28, 18, -24)
    ..cubicTo(34, -21, 44, -10, 50, 5)
    ..cubicTo(44, 10, 38, 12, 30, 13)
    ..cubicTo(10, 18, -30, 15, -50, 0)
    ..close();
  // Iride e pupilla, coperte in parte dalla palpebra.
  c.save();
  c.clipPath(white);
  final iris = Path()..addOval(Rect.fromCircle(center: const Offset(-2, -3), radius: 20));
  k.radial(c, iris, const Offset(-2, -3), 20, strength: 0.75, invert: true);
  k.soft(c, iris, strength: 0.25, blur: 1);
  final rays = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.1
    ..color = k.t.color.withAlpha((k.t.color.a * 255 * 0.55).round());
  for (var i = 0; i < 36; i++) {
    final a = i * math.pi / 18;
    c.drawLine(pol(-2, -3, 9, a), pol(-2, -3, 18.5, a + 0.06), rays);
  }
  ci(c, k.t, -2, -3, 20);
  ci(c, k.solid, -2, -3, 8.5);
  // Ombra della palpebra superiore sul bulbo.
  k.soft(c, ovPath(0, -24, 120, 30), strength: 0.5, blur: 6);
  // Bianco dell'occhio leggermente in ombra verso gli angoli.
  k.soft(c, ovPath(-48, 0, 26, 30), strength: 0.25, blur: 6);
  k.soft(c, ovPath(46, 6, 18, 22), strength: 0.3, blur: 5);
  c.restore();
  // Palpebra superiore (spessa) e piega.
  k.stroke(c, [-52, 1, -38, -17, -10, -27, 18, -24, 38, -16, 50, 5], w0: 1.4, w1: 1.0, peak: 5.0);
  k.stroke(c, [-44, -10, -28, -32, 4, -40, 30, -32, 42, -16], w0: 0.4, w1: 0.6, peak: 2.0, alpha: 0.45);
  k.soft(c, curvePath([-46, -10, -28, -32, 4, -40, 30, -32, 42, -16, 30, -26, 4, -30, -28, -24], close: true), strength: 0.25, blur: 4);
  // Palpebra inferiore e rima.
  k.stroke(c, [-48, 2, -30, 12, 0, 17, 30, 13, 48, 7], w0: 0.4, w1: 1.0, peak: 1.8, alpha: 0.5);
  k.stroke(c, [-40, 12, -12, 23, 20, 21, 40, 15], w0: 0.3, w1: 0.3, peak: 1.0, alpha: 0.22);
  // Caruncola (angolo interno).
  k.stroke(c, [44, 2, 47, 7, 44, 11], w0: 0.8, w1: 0.8, peak: 2.2, alpha: 0.7);
  // Ciglia superiori: più lunghe verso l'esterno.
  for (var i = 0; i < 18; i++) {
    final t = i / 17; // 0 esterno, 1 interno
    final p = _bez(const Offset(-52, 1), const Offset(-38, -18), const Offset(-8, -28), const Offset(18, -24), t * 0.95);
    final len = 15 - 9 * t;
    final d0 = Offset(-0.55 + 0.5 * t, -1);
    final dir = d0 / d0.distance;
    final q = p + dir * len;
    final m = p + dir * (len * 0.5) + const Offset(-3, 1);
    k.stroke(c, [p.dx, p.dy, m.dx, m.dy, q.dx, q.dy], w0: 1.6, w1: 0.1, peak: 1.6, alpha: 0.75);
  }
  // Ciglia inferiori, corte e rade.
  for (var i = 0; i < 7; i++) {
    final t = i / 6;
    final p = _bez(const Offset(-46, 4), const Offset(-30, 14), const Offset(0, 19), const Offset(28, 15), t * 0.8);
    k.stroke(c, [p.dx, p.dy, p.dx - 2, p.dy + 5], w0: 0.8, w1: 0.1, peak: 0.8, alpha: 0.4);
  }
}

Offset _bez(Offset a, Offset b, Offset c, Offset d, double t) {
  final u = 1 - t;
  return a * (u * u * u) + b * (3 * u * u * t) + c * (3 * u * t * t) + d * (t * t * t);
}

void portraitEyes(Canvas c, LessonInk k) {
  for (final right in [false, true]) {
    c.save();
    c.translate(right ? 588 : 412, 470);
    if (right) c.scale(-1, 1);
    _eyeLocal(c, k);
    c.restore();
  }
  // Riflessi di luce, nella stessa posizione in entrambi gli occhi (luce da sinistra).
  for (final x in [410.0, 586.0]) {
    ci(c, Paint()..color = _white, x - 7, 460, 4.8);
    ci(c, Paint()..color = _white.withAlpha(150), x + 7, 470, 2.0);
  }
}

// ------------------------------------------------------------ sopracciglia

void portraitBrows(Canvas c, LessonInk k) {
  final rnd = math.Random(11);
  for (final right in [false, true]) {
    double mx(double x) => right ? 1000 - x : x;
    double by(double t) => 430 - 24 * math.sin(math.pi * math.min(1, t * 1.15)) + 6 * t;
    final top = <double>[], bot = <double>[];
    for (var j = 0; j <= 10; j++) {
      final t = j / 10;
      final h = 14 * (1 - t) + 3 * t;
      top.addAll([mx(472 - 126 * t), by(t) - h / 2]);
      bot.insertAll(0, [mx(472 - 126 * t), by(t) + h / 2]);
    }
    k.soft(c, curvePath([...top, ...bot], close: true), strength: right ? 0.45 : 0.38, blur: 3.5);
    for (var i = 0; i < 70; i++) {
      final t = rnd.nextDouble(); // 0 interno, 1 coda
      final x = 472 - 126 * t;
      final y = by(t);
      final h = 14 * (1 - t) + 3 * t;
      final v = (rnd.nextDouble() - 0.5) * h;
      final p = Offset(mx(x), y + v);
      // Peli verticali all'attacco, poi inclinati verso la coda.
      final ang = t < 0.15 ? -math.pi / 2 - 0.45 : math.pi + 0.3 - 0.45 * t;
      final dx = math.cos(ang) * (right ? -1 : 1), dy = math.sin(ang);
      final len = (t < 0.15 ? 8 : 11) + rnd.nextDouble() * 7;
      final q = p + Offset(dx, dy) * len;
      final m = p + Offset(dx, dy) * (len * 0.5) + const Offset(0, -2);
      k.stroke(c, [p.dx, p.dy, m.dx, m.dy, q.dx, q.dy], w0: 1.2, w1: 0.1, peak: 1.5, alpha: 0.35 + rnd.nextDouble() * 0.3);
    }
  }
}

// ------------------------------------------------------------------- naso

void portraitNose(Canvas c, LessonInk k) {
  // Dorso: solo un accenno sul lato in luce.
  k.stroke(c, [480, 450, 474, 500, 468, 548], w0: 0.4, w1: 0.6, peak: 2.4, alpha: 0.35);
  // Ali del naso.
  k.stroke(c, [466, 564, 454, 576, 454, 590], w0: 0.3, w1: 0.4, peak: 2.2, alpha: 0.5);
  k.stroke(c, [534, 564, 546, 576, 546, 590], w0: 0.3, w1: 0.6, peak: 2.8, alpha: 0.65);
  k.soft(c, ovPath(536, 580, 26, 30), strength: 0.18, blur: 6);
  // Narici.
  for (final s in [-1.0, 1.0]) {
    final n = curvePath([500 + s * 29, 597, 500 + s * 20, 591, 500 + s * 9, 595, 500 + s * 18, 600], close: true);
    k.soft(c, n, strength: s > 0 ? 0.85 : 0.7, blur: 2.2);
  }
  // Base della punta e columella.
  k.stroke(c, [488, 600, 500, 604, 512, 600], w0: 0.3, w1: 0.3, peak: 1.4, alpha: 0.4);
}

// ------------------------------------------------------------------ bocca

void portraitMouth(Canvas c, LessonInk k) {
  const upper = <double>[428, 653, 456, 640, 486, 628, 500, 634, 514, 628, 544, 640, 572, 653];
  const line = <double>[426, 654, 458, 650, 488, 655, 500, 658, 512, 655, 542, 650, 574, 654];
  const lower = <double>[436, 658, 466, 680, 500, 688, 534, 680, 564, 658];
  final upperArea = curvePath([...upper, 574, 654, 542, 650, 512, 655, 500, 658, 488, 655, 458, 650], close: true);
  // Labbro superiore in ombra (è rivolto verso il basso).
  k.tone(c, upperArea, const Offset(500, 657), const Offset(500, 626), strength: 0.55);
  k.soft(c, upperArea, strength: 0.18, blur: 2);
  k.stroke(c, upper, w0: 0.6, w1: 0.6, peak: 2.0, alpha: 0.55);
  // Rima delle labbra: la linea più scura.
  k.stroke(c, line, w0: 1.5, w1: 1.5, peak: 4.6);
  k.stroke(c, [428, 653, 421, 658], w0: 2.0, w1: 0.3, peak: 2.4);
  k.stroke(c, [572, 653, 579, 658], w0: 2.0, w1: 0.3, peak: 2.6);
  // Labbro inferiore: solo ombra sotto e lieve tono, il resto in luce.
  final lowerArea = curvePath([...lower, 534, 662, 500, 662, 466, 662], close: true);
  k.tone(c, lowerArea, const Offset(500, 690), const Offset(500, 666), strength: 0.24);
  k.stroke(c, lower, w0: 0.2, w1: 0.2, peak: 1.4, alpha: 0.35);
  // Filtro (solco tra naso e labbro).
  k.stroke(c, [492, 606, 490, 618, 489, 630], w0: 0.3, w1: 0.6, peak: 1.6, alpha: 0.35);
  k.stroke(c, [508, 606, 510, 618, 511, 630], w0: 0.3, w1: 0.6, peak: 1.8, alpha: 0.45);
}

// ----------------------------------------------------- capelli, orecchio, collo

const _leftInner = <double>[470, 180, 420, 206, 360, 258, 318, 340, 300, 440, 300, 540, 318, 640, 340, 740, 346, 830, 334, 930];
const _leftOuter = <double>[470, 136, 368, 114, 272, 166, 224, 284, 208, 430, 224, 570, 236, 700, 234, 800, 218, 880, 188, 950];
const _rightInner = <double>[470, 180, 556, 196, 630, 238, 676, 300, 694, 372, 734, 440, 756, 520, 756, 640, 744, 760, 752, 860];
const _rightOuter = <double>[470, 136, 584, 112, 700, 152, 770, 252, 798, 380, 800, 500, 802, 620, 792, 740, 792, 840, 804, 940];

Path _hairMass(List<double> inner, List<double> outer) {
  final pts = <double>[...inner];
  for (var j = outer.length ~/ 2 - 1; j >= 0; j--) {
    pts.addAll([outer[j * 2], outer[j * 2 + 1]]);
  }
  return curvePath(pts, close: true);
}

void _strands(Canvas c, LessonInk k, List<double> inner, List<double> outer, int seed, {required bool shadowSide}) {
  final rnd = math.Random(seed);
  final n = inner.length ~/ 2;
  const count = 78;
  for (var s = 0; s < count; s++) {
    // Ciocche: i capelli si raggruppano invece di essere equidistanti.
    final clump = (s ~/ 6) / (count / 6);
    final u = (clump + rnd.nextDouble() * 0.11).clamp(0.0, 1.0);
    final phase = rnd.nextDouble() * 6;
    final end = n - (rnd.nextDouble() < 0.35 ? 1 + rnd.nextInt(3) : 0);
    final start = rnd.nextDouble() < 0.25 ? 1 + rnd.nextInt(2) : 0;
    final xy = <double>[];
    for (var j = start; j < end; j++) {
      final ix = inner[j * 2], iy = inner[j * 2 + 1], ox = outer[j * 2], oy = outer[j * 2 + 1];
      final wave = math.sin(j * 0.9 + phase) * 7 * u * (j / n);
      final tail = j == end - 1 ? (rnd.nextDouble() - 0.3) * 50 : 0.0;
      xy.addAll([ix + (ox - ix) * u + wave, iy + (oy - iy) * u + tail]);
    }
    if (xy.length < 6) continue;
    // Più scure vicino al viso e sul lato in ombra.
    final dark = (1 - u) * 0.35 + (shadowSide ? 0.25 : 0.0);
    k.stroke(c, xy, w0: 1.0, w1: 0.1, peak: 1.2 + rnd.nextDouble() * 1.4, alpha: 0.14 + dark * 0.7 + rnd.nextDouble() * 0.16);
  }
}

void portraitNeck(Canvas c, LessonInk k, {bool bust = true}) {
  k.stroke(c, [398, 722, 396, 800, 388, 864], w0: 2.6, w1: 1.0, peak: 3.6, alpha: 0.85);
  k.stroke(c, [606, 718, 612, 800, 624, 864], w0: 2.6, w1: 1.2, peak: 5.0, alpha: 0.95);
  k.stroke(c, [414, 776, 444, 850, 476, 906], w0: 0.3, w1: 0.3, peak: 1.6, alpha: 0.3);
  k.stroke(c, [590, 776, 560, 850, 526, 906], w0: 0.3, w1: 0.3, peak: 1.8, alpha: 0.35);
  if (!bust) return;
  k.stroke(c, [388, 862, 330, 892, 230, 916, 120, 962], w0: 2.4, w1: 1.2, peak: 3.8, alpha: 0.85);
  k.stroke(c, [624, 862, 680, 890, 780, 914, 890, 958], w0: 2.4, w1: 1.2, peak: 4.6, alpha: 0.9);
  k.stroke(c, [446, 918, 404, 906, 336, 914], w0: 0.4, w1: 0.4, peak: 2.4, alpha: 0.5);
  k.stroke(c, [554, 918, 596, 906, 664, 914], w0: 0.4, w1: 0.4, peak: 2.6, alpha: 0.55);
  k.stroke(c, [488, 914, 500, 922, 512, 914], w0: 0.4, w1: 0.4, peak: 1.8, alpha: 0.45);
}

void portraitHair(Canvas c, LessonInk k) {
  final left = _hairMass(_leftInner, _leftOuter);
  final right = _hairMass(_rightInner, _rightOuter);
  // Massa tonale: scura sotto e verso il viso, più chiara sulla calotta (luce).
  k.soft(c, left, strength: 0.3, blur: 10);
  k.soft(c, right, strength: 0.42, blur: 10);
  // Lato verso il viso più scuro (la massa gira in ombra).
  final innerShade = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 34
    ..color = k.t.color.withAlpha((k.t.color.a * 255 * 0.35).round())
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
  c.save();
  c.clipPath(Path.combine(PathOperation.union, left, right));
  c.drawPath(curvePath(_leftInner), innerShade);
  c.drawPath(curvePath(_rightInner), innerShade);
  // Riflesso lucido sulla calotta.
  c.drawPath(
    curvePath([300, 250, 380, 175, 470, 158, 580, 165, 690, 230]),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26
      ..color = _white.withAlpha(150)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
  );
  c.restore();
  _strands(c, k, _leftInner, _leftOuter, 3, shadowSide: false);
  _strands(c, k, _rightInner, _rightOuter, 5, shadowSide: true);
  // Ombra della massa sul viso lungo l'attaccatura.
  c.save();
  c.clipPath(portraitFaceArea());
  final edge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 30
    ..color = k.t.color.withAlpha((k.t.color.a * 255 * 0.3).round())
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
  c.drawPath(curvePath(_leftInner.sublist(0, 14)), edge);
  c.drawPath(curvePath(_rightInner.sublist(0, 12)), edge);
  c.restore();
  // La riga.
  k.stroke(c, [470, 182, 476, 160, 486, 140], w0: 1.6, w1: 0.2, peak: 2.2, alpha: 0.7);
  // Ciocche isolate che danno leggerezza.
  final rnd = math.Random(9);
  for (var i = 0; i < 7; i++) {
    final x = 380 + rnd.nextDouble() * 240;
    k.stroke(c, [470, 150, x, 120 - rnd.nextDouble() * 20, x + 40, 150 + rnd.nextDouble() * 30], w0: 0.8, w1: 0.1, peak: 1.0, alpha: 0.4);
  }
}

void portraitEar(Canvas c, LessonInk k) {
  // Orecchio destro scoperto: i capelli passano dietro.
  final ear = curvePath([700, 446, 726, 428, 748, 456, 744, 520, 732, 572, 714, 600, 700, 604], close: true);
  c.drawPath(ear, Paint()..color = _white);
  k.stroke(c, [700, 446, 726, 428, 748, 456, 744, 520, 732, 572, 714, 600, 700, 604], w0: 1.4, w1: 1.2, peak: 3.6);
  k.stroke(c, [712, 462, 730, 466, 732, 520, 718, 560], w0: 0.4, w1: 0.6, peak: 2.2, alpha: 0.7);
  k.soft(c, ovPath(716, 522, 20, 54), strength: 0.45, blur: 5);
  k.soft(c, ovPath(706, 470, 14, 30), strength: 0.3, blur: 4);
}

// ------------------------------------------------------------------- ombre

void portraitShading(Canvas c, LessonInk k, {bool bust = true}) {
  c.save();
  c.clipPath(portraitFaceArea());
  // Piano laterale del volto in ombra.
  k.soft(c, polyPath([620, 300, 790, 300, 790, 780, 530, 800, 600, 700, 640, 560, 630, 420], close: true), strength: 0.4, blur: 34);
  k.soft(c, polyPath([300, 300, 330, 300, 340, 600, 380, 720, 300, 720], close: true), strength: 0.12, blur: 18);
  // Orbite e radice del naso.
  k.soft(c, ovPath(412, 446, 140, 64), strength: 0.2, blur: 14);
  k.soft(c, ovPath(590, 446, 150, 70), strength: 0.32, blur: 14);
  k.soft(c, ovPath(466, 468, 34, 46), strength: 0.28, blur: 10);
  k.soft(c, ovPath(536, 468, 38, 50), strength: 0.42, blur: 10);
  // Naso: lato in ombra e ombra portata.
  k.soft(c, polyPath([510, 440, 526, 440, 550, 586, 520, 596], close: true), strength: 0.4, blur: 9);
  k.soft(c, ovPath(508, 614, 76, 18), strength: 0.5, blur: 7);
  // Zigomi e guance.
  k.soft(c, polyPath([604, 560, 690, 520, 676, 660, 596, 700], close: true), strength: 0.26, blur: 22);
  k.soft(c, polyPath([310, 540, 372, 560, 378, 640, 330, 640], close: true), strength: 0.1, blur: 20);
  // Sotto il labbro e mento.
  k.soft(c, ovPath(502, 702, 86, 22), strength: 0.38, blur: 8);
  k.soft(c, ovPath(530, 752, 110, 40), strength: 0.25, blur: 14);
  c.restore();
  // Collo: ombra portata dalla mandibola.
  c.save();
  c.clipPath(_neckArea());
  k.soft(c, curvePath([380, 720, 500, 790, 640, 720, 640, 840, 520, 846, 400, 800], close: true), strength: 0.5, blur: 16);
  k.soft(c, polyPath([580, 720, 660, 720, 660, 920, 600, 920], close: true), strength: 0.3, blur: 16);
  c.restore();
  if (!bust) return;
  // Fondo a tratteggio libero dal lato in luce, per staccare la figura.
  final rnd = math.Random(21);
  c.save();
  c.clipPath(Path.combine(
    PathOperation.difference,
    Path()..addRect(const Rect.fromLTWH(0, 0, 1000, 880)),
    _hairMass(_leftInner, _leftOuter),
  ));
  for (var i = 0; i < 70; i++) {
    final y = 150 + i * 10.0 + rnd.nextDouble() * 6;
    // Il tratteggio segue la sagoma dei capelli e sfuma allontanandosi.
    final edge = 232 - 30 * math.sin((y - 150) / 700 * math.pi) * 0.3;
    final len = 70 + rnd.nextDouble() * 110 * (1 - (y - 150) / 900);
    final x1 = edge + 8, x0 = x1 - len;
    k.stroke(c, [x0, y + len * 0.45, (x0 + x1) / 2, y + len * 0.2, x1, y], w0: 0.2, w1: 1.0, peak: 1.6, alpha: 0.18 + rnd.nextDouble() * 0.22);
  }
  c.restore();
}

/// Ritratto completo (per miniature e per la «foto» di esempio).
/// Gli occhi del ritratto cadono in ([cx], [cy]); [s] = 1 è la grandezza della lezione.
void portraitAt(Canvas c, LessonInk k, double cx, double cy, double s, {bool bust = false}) {
  c.save();
  c.translate(cx - 500 * s, cy - 470 * s);
  c.scale(s);
  portraitContour(c, k);
  portraitNeck(c, k, bust: bust);
  portraitEyes(c, k);
  portraitBrows(c, k);
  portraitNose(c, k);
  portraitMouth(c, k);
  portraitHair(c, k);
  portraitEar(c, k);
  portraitShading(c, k, bust: bust);
  c.restore();
}
