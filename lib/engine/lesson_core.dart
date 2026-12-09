import 'dart:math' as math;
import 'dart:ui';
import 'dart:ui' as ui;

/// Struttura del corso di disegno e strumenti per disegnare le illustrazioni.
/// Ogni passo disegna solo le linee nuove in uno spazio 1000×1000.

typedef StepPainter = void Function(Canvas c, LessonInk k);

class LessonStep {
  final String title;
  final String text;
  final StepPainter draw;

  /// Consiglio facoltativo mostrato sotto il testo.
  final String? tip;

  /// Linee di costruzione: nel disegno finito restano appena visibili.
  final bool guide;

  /// Tavola d'autore mostrata in questo passo (al posto dei passi precedenti).
  final String? plate;
  const LessonStep(this.title, this.text, this.draw, {this.tip, this.guide = false, this.plate});

  /// Passo illustrato da una tavola del corso di Bargue.
  const LessonStep.tavola(this.title, this.text, String this.plate, {this.tip, StepPainter? overlay})
      : draw = overlay ?? _noDraw,
        guide = false;
}

void _noDraw(Canvas c, LessonInk k) {}

class Lesson {
  final String id;
  final String area;
  final String title;
  final String subtitle;
  final String level; // Base, Intermedio, Avanzato
  final int minutes;
  final String intro;
  final List<String> goals;
  final String materials;
  final List<String> tips;
  final List<String> mistakes;
  final List<String> exercises;
  final List<LessonStep> steps;

  /// Tavola che rappresenta la lezione (copertina e disegno finito).
  final String? plate;

  /// Tavola proposta come modello da copiare nell'esercizio.
  final String? practicePlate;

  /// Corso a cui appartiene: 'disegno' o 'pittura'.
  final String course;

  /// Pennello e carta proposti per l'esercizio (id del pennello, nome della carta).
  final String? brush;
  final String? paper;

  /// Se mostrare i passi sovrapposti al foglio durante l'esercizio.
  final bool guideOverlay;
  const Lesson({
    required this.id,
    required this.area,
    required this.title,
    required this.subtitle,
    required this.intro,
    required this.steps,
    this.level = 'Base',
    this.minutes = 20,
    this.goals = const [],
    this.materials = 'Matita HB per le linee guida, 2B o 4B per i contorni e le ombre, gomma pane.',
    this.tips = const [],
    this.mistakes = const [],
    this.exercises = const [],
    this.plate,
    this.practicePlate,
    this.course = 'disegno',
    this.brush,
    this.paper,
    this.guideOverlay = true,
  });

  /// Tutte le tavole usate dalla lezione (copertina, passi, modello).
  Set<String> get plateNames => {
        if (plate != null) plate!,
        if (practicePlate != null) practicePlate!,
        for (final s in steps)
          if (s.plate != null) s.plate!,
      };

  bool get usesPlates => plate != null || steps.any((s) => s.plate != null);
}

class LessonArea {
  final String name;
  final String description;
  final String course;
  const LessonArea(this.name, this.description, {this.course = 'disegno'});
}

/// Inchiostro dei passi: diverse matite (guida, linea, contorno, dettaglio),
/// tratteggi e sfumature. Nel passo corrente tutto è nel colore di evidenza.
class LessonInk {
  final Color ink;
  final bool current;
  final bool finished;
  final bool guideStep;
  LessonInk(this.ink, {required this.current, required this.finished, this.guideStep = false});

  Color _a(double f) => ink.withAlpha((ink.a * 255 * f).round().clamp(0, 255).toInt());

  double get _guideF => finished ? 0.1 : (current ? 0.85 : 0.45);
  double get _lineF => guideStep ? _guideF : 1.0;

  Paint _stroke(double w, double f) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = w
    ..color = _a(f);

  /// Linea guida leggera.
  Paint get g => _stroke(2.4, _guideF);

  /// Linea normale.
  Paint get l => _stroke(4.2, _lineF);

  /// Contorno deciso.
  Paint get b => _stroke(6.5, _lineF);

  /// Dettaglio sottile.
  Paint get t => _stroke(2.6, _lineF * 0.9);

  /// Riempimento pieno (pupille, ombre nette).
  Paint get solid => Paint()..color = _a(_lineF * 0.92);

  /// Riempimento a colore vero (lezioni sul colore).
  Paint fill(Color c) => Paint()..color = c;

  /// Tratteggio parallelo dentro [area].
  void hatch(Canvas c, Path area, {double angle = -0.7, double gap = 13, bool cross = false, double width = 2.2, double strength = 0.75}) {
    final r = area.getBounds();
    c.save();
    c.clipPath(area);
    final p = _stroke(width, _lineF * strength);
    void lines(double a) {
      final dx = math.cos(a), dy = math.sin(a);
      final nx = -dy, ny = dx;
      final cx = r.center.dx, cy = r.center.dy;
      final half = (r.width + r.height);
      for (var s = -half; s <= half; s += gap) {
        final ox = cx + nx * s, oy = cy + ny * s;
        c.drawLine(Offset(ox - dx * half, oy - dy * half), Offset(ox + dx * half, oy + dy * half), p);
      }
    }

    lines(angle);
    if (cross) lines(angle + math.pi / 2.6);
    c.restore();
  }

  /// Sfumatura di grafite da [from] (scuro) a [to] (chiaro) dentro [area].
  void tone(Canvas c, Path area, Offset from, Offset to, {double strength = 0.35}) {
    c.drawPath(
      area,
      Paint()
        ..shader = ui.Gradient.linear(from, to, [_a(_lineF * strength), _a(0)]),
    );
  }

  /// Sfumatura radiale (ombre morbide, volumi).
  void radial(Canvas c, Path area, Offset center, double radius, {double strength = 0.35, bool invert = false}) {
    final colors = invert ? [_a(0), _a(_lineF * strength)] : [_a(_lineF * strength), _a(0)];
    c.drawPath(area, Paint()..shader = ui.Gradient.radial(center, radius, colors));
  }

  /// Ombra morbida di grafite: riempie [area] con un tono sfocato di raggio [blur].
  void soft(Canvas c, Path area, {double strength = 0.3, double blur = 18}) {
    c.drawPath(
      area,
      Paint()
        ..color = _a(_lineF * strength)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
    );
  }

  /// Linea a pressione variabile: [w0] all'inizio, [w1] alla fine, più spessa al centro di [peak].
  void stroke(Canvas c, List<double> xy, {double w0 = 1.5, double w1 = 1.5, double peak = 4, double alpha = 1, bool smooth = true}) {
    final pts = sampleCurve(xy, smooth: smooth);
    if (pts.length < 2) return;
    final left = <Offset>[], right = <Offset>[];
    for (var i = 0; i < pts.length; i++) {
      final a = pts[math.max(0, i - 1)], b = pts[math.min(pts.length - 1, i + 1)];
      final d = b - a;
      final len = d.distance == 0 ? 1.0 : d.distance;
      final n = Offset(-d.dy / len, d.dx / len);
      final t = i / (pts.length - 1);
      final base = w0 + (w1 - w0) * t;
      final w = (base + (peak - base) * math.sin(math.pi * t)) / 2;
      left.add(pts[i] + n * w);
      right.add(pts[i] - n * w);
    }
    final path = Path()..moveTo(left.first.dx, left.first.dy);
    for (final p in left.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    for (final p in right.reversed) {
      path.lineTo(p.dx, p.dy);
    }
    path.close();
    c.drawPath(path, Paint()..color = _a(_lineF * alpha));
  }

  /// Tratto affusolato (più spesso al centro): per contorni eleganti, capelli, petali.
  void taper(Canvas c, List<double> xy, double width, {bool smooth = true}) {
    final pts = sampleCurve(xy, smooth: smooth);
    if (pts.length < 2) return;
    final left = <Offset>[], right = <Offset>[];
    for (var i = 0; i < pts.length; i++) {
      final a = pts[math.max(0, i - 1)], b = pts[math.min(pts.length - 1, i + 1)];
      final d = b - a;
      final len = d.distance == 0 ? 1.0 : d.distance;
      final n = Offset(-d.dy / len, d.dx / len);
      final t = i / (pts.length - 1);
      final w = width * (0.2 + 0.8 * math.pow(math.sin(math.pi * t), 0.6)) / 2;
      left.add(pts[i] + n * w);
      right.add(pts[i] - n * w);
    }
    final path = Path()..moveTo(left.first.dx, left.first.dy);
    for (final p in left.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    for (final p in right.reversed) {
      path.lineTo(p.dx, p.dy);
    }
    path.close();
    c.drawPath(path, Paint()..color = _a(_lineF));
  }
}

// ---------------------------------------------------------------------------
// Aiuti geometrici (usati da tutte le lezioni)

void ln(Canvas c, Paint p, double x1, double y1, double x2, double y2) => c.drawLine(Offset(x1, y1), Offset(x2, y2), p);

void ov(Canvas c, Paint p, double cx, double cy, double w, double h) =>
    c.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: w, height: h), p);

Path ovPath(double cx, double cy, double w, double h) =>
    Path()..addOval(Rect.fromCenter(center: Offset(cx, cy), width: w, height: h));

void ci(Canvas c, Paint p, double cx, double cy, double r) => c.drawCircle(Offset(cx, cy), r, p);

Path ciPath(double cx, double cy, double r) => Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));

void dash(Canvas c, Paint p, double x1, double y1, double x2, double y2, {double on = 16, double off = 11}) {
  final dx = x2 - x1, dy = y2 - y1;
  final len = math.sqrt(dx * dx + dy * dy);
  if (len == 0) return;
  final ux = dx / len, uy = dy / len;
  var d = 0.0;
  while (d < len) {
    final e = math.min(d + on, len);
    c.drawLine(Offset(x1 + ux * d, y1 + uy * d), Offset(x1 + ux * e, y1 + uy * e), p);
    d = e + off;
  }
}

/// Campiona una curva morbida (Catmull-Rom) che passa per i punti dati.
List<Offset> sampleCurve(List<double> xy, {bool smooth = true, bool close = false, int per = 12}) {
  final n = xy.length ~/ 2;
  Offset pt(int i) {
    if (close) {
      final k = ((i % n) + n) % n;
      return Offset(xy[k * 2], xy[k * 2 + 1]);
    }
    final k = math.max(0, math.min(n - 1, i));
    return Offset(xy[k * 2], xy[k * 2 + 1]);
  }

  if (!smooth || n < 3) return [for (var i = 0; i < n; i++) pt(i)];
  final out = <Offset>[];
  final segs = close ? n : n - 1;
  for (var i = 0; i < segs; i++) {
    final p0 = pt(i - 1), p1 = pt(i), p2 = pt(i + 1), p3 = pt(i + 2);
    for (var s = 0; s < per; s++) {
      final t = s / per, t2 = t * t, t3 = t2 * t;
      out.add(Offset(
        0.5 * (2 * p1.dx + (-p0.dx + p2.dx) * t + (2 * p0.dx - 5 * p1.dx + 4 * p2.dx - p3.dx) * t2 +
            (-p0.dx + 3 * p1.dx - 3 * p2.dx + p3.dx) * t3),
        0.5 * (2 * p1.dy + (-p0.dy + p2.dy) * t + (2 * p0.dy - 5 * p1.dy + 4 * p2.dy - p3.dy) * t2 +
            (-p0.dy + 3 * p1.dy - 3 * p2.dy + p3.dy) * t3),
      ));
    }
  }
  out.add(close ? pt(0) : pt(n - 1));
  return out;
}

Path curvePath(List<double> xy, {bool close = false}) {
  final pts = sampleCurve(xy, close: close);
  final p = Path()..moveTo(pts.first.dx, pts.first.dy);
  for (final q in pts.skip(1)) {
    p.lineTo(q.dx, q.dy);
  }
  if (close) p.close();
  return p;
}

void curve(Canvas c, Paint p, List<double> xy, {bool close = false}) => c.drawPath(curvePath(xy, close: close), p);

Path polyPath(List<double> xy, {bool close = false}) {
  final p = Path()..moveTo(xy[0], xy[1]);
  for (var i = 2; i < xy.length; i += 2) {
    p.lineTo(xy[i], xy[i + 1]);
  }
  if (close) p.close();
  return p;
}

void poly(Canvas c, Paint p, List<double> xy, {bool close = false}) => c.drawPath(polyPath(xy, close: close), p);

Offset pol(double cx, double cy, double r, double a) => Offset(cx + math.cos(a) * r, cy + math.sin(a) * r);

/// Petalo/foglia a mandorla tra due punti.
Path leaf(Offset a, Offset b, double width) {
  final mid = Offset.lerp(a, b, 0.5)!;
  final d = b - a;
  final l = d.distance;
  final n = Offset(-d.dy / l, d.dx / l) * width;
  return Path()
    ..moveTo(a.dx, a.dy)
    ..quadraticBezierTo(mid.dx + n.dx, mid.dy + n.dy, b.dx, b.dy)
    ..quadraticBezierTo(mid.dx - n.dx, mid.dy - n.dy, a.dx, a.dy)
    ..close();
}

/// Occhio a mandorla frontale; restituisce la forma per ritagli.
Path eyeShape(double cx, double cy, double w, {bool left = true}) {
  final h = w * 0.42;
  final s = left ? 1.0 : -1.0;
  return Path()
    ..moveTo(cx - s * w / 2, cy + h * 0.05)
    ..cubicTo(cx - s * w * 0.25, cy - h * 0.95, cx + s * w * 0.3, cy - h * 0.9, cx + s * w / 2, cy - h * 0.08)
    ..cubicTo(cx + s * w * 0.25, cy + h * 0.6, cx - s * w * 0.25, cy + h * 0.62, cx - s * w / 2, cy + h * 0.05)
    ..close();
}

/// Disegna l'occhio completo (forma, iride, pupilla, riflesso).
void eye(Canvas c, LessonInk k, double cx, double cy, double w, {bool left = true, bool lid = true}) {
  final shape = eyeShape(cx, cy, w, left: left);
  c.drawPath(shape, k.l);
  c.save();
  c.clipPath(shape);
  final ir = w * 0.23;
  final icx = cx + (left ? 1 : -1) * w * 0.02, icy = cy - w * 0.04;
  c.drawCircle(Offset(icx, icy), ir, k.t);
  k.hatch(c, ciPath(icx, icy, ir), angle: 0.3, gap: 6, width: 1.4, strength: 0.6);
  c.drawCircle(Offset(icx, icy), ir * 0.45, k.solid);
  c.drawCircle(Offset(icx + ir * 0.35, icy - ir * 0.35), ir * 0.2, Paint()..color = const Color(0xFFFFFFFF));
  c.restore();
  if (lid) {
    final h = w * 0.42;
    curve(c, k.t, [cx - w * 0.42, cy - h * 0.55, cx, cy - h * 1.25, cx + w * 0.45, cy - h * 0.6]);
  }
}
