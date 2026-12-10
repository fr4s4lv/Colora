import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/painting.dart' show Alignment, HSLColor, LinearGradient, RadialGradient;

/// Caleidoscopio: vetri colorati in una cella rotonda che cadono e si rimescolano
/// quando si gira il tubo; due specchi a V li moltiplicano in [spicchi] settori.

enum FormaVetri { vetri, perline, misti }

enum FondoCaleido {
  controluce('Controluce', Color(0xFFFBF5E6), true),
  cielo('Cielo', Color(0xFFE6F0F7), true),
  notte('Notte', Color(0xFF0E0C12), false),
  inchiostro('Inchiostro', Color(0xFF14213D), false);

  final String label;
  final Color color;

  /// Fondo luminoso: la luce passa attraverso i vetri (come in un caleidoscopio vero).
  final bool luminoso;
  const FondoCaleido(this.label, this.color, this.luminoso);
}

class Vetro {
  Offset p, v;
  double a, w;
  final double r;
  final int shape; // 0 scheggia, 1 perlina, 2 goccia, 3 bastoncino
  final int colorIdx;
  final List<Offset> verts; // vertici unitari della scheggia
  Vetro(this.p, this.v, this.a, this.w, this.r, this.shape, this.colorIdx, this.verts);

  Vetro copy() => Vetro(p, v, a, w, r, shape, colorIdx, verts);
}

class TrattoCaleido {
  final List<Offset> pts; // coordinate della cella (raggio 1)
  final Color color;
  final double width; // frazione del raggio
  TrattoCaleido(this.pts, this.color, this.width);
}

class ScenaCaleido {
  List<Color> palette;
  int spicchi;
  FormaVetri forma;
  FondoCaleido fondo;
  int quanti;
  double tubo = 0; // rotazione del tubo
  final List<Vetro> vetri = [];
  final List<TrattoCaleido> tratti = [];
  int seed;

  ScenaCaleido({
    required this.palette,
    this.spicchi = 12,
    this.forma = FormaVetri.misti,
    this.fondo = FondoCaleido.controluce,
    this.quanti = 60,
    this.seed = 1,
  }) {
    nuoviVetri();
  }

  ScenaCaleido copia() {
    final s = ScenaCaleido(palette: palette, spicchi: spicchi, forma: forma, fondo: fondo, quanti: 0, seed: seed)
      ..tubo = tubo;
    s.vetri
      ..clear()
      ..addAll(vetri.map((v) => v.copy()));
    s.tratti.addAll(tratti);
    return s;
  }

  void nuoviVetri([int? newSeed]) {
    if (newSeed != null) seed = newSeed;
    final rnd = math.Random(seed);
    vetri.clear();
    for (var i = 0; i < quanti; i++) {
      final shape = switch (forma) {
        FormaVetri.vetri => rnd.nextDouble() < 0.85 ? 0 : 3,
        FormaVetri.perline => rnd.nextDouble() < 0.8 ? 1 : 2,
        FormaVetri.misti => [0, 0, 0, 1, 1, 2, 3][rnd.nextInt(7)],
      };
      // la cella è piena: i vetri si sostengono a vicenda e coprono tutto il cerchio
      final k = math.sqrt(60 / math.max(16, quanti));
      final r = k *
          switch (shape) {
            1 => 0.09 + rnd.nextDouble() * 0.06,
            3 => 0.17 + rnd.nextDouble() * 0.09,
            _ => 0.13 + rnd.nextDouble() * 0.12,
          };
      final n = 3 + rnd.nextInt(4);
      final verts = <Offset>[];
      for (var k = 0; k < n; k++) {
        final a = k * 2 * math.pi / n + (rnd.nextDouble() - 0.5) * 1.1 * math.pi / n;
        final rr = 0.55 + rnd.nextDouble() * 0.45;
        verts.add(Offset(math.cos(a) * rr, math.sin(a) * rr));
      }
      final ang = rnd.nextDouble() * 2 * math.pi, dist = math.sqrt(rnd.nextDouble()) * (0.95 - r);
      vetri.add(Vetro(Offset(math.cos(ang) * dist, math.sin(ang) * dist), Offset.zero, rnd.nextDouble() * math.pi * 2,
          0, r, shape, rnd.nextInt(1 << 20), verts));
    }
  }

  /// Scuote i vetri.
  void agita([int? s]) {
    final rnd = math.Random(s ?? DateTime.now().microsecond);
    for (final v in vetri) {
      v.v += Offset(rnd.nextDouble() - 0.5, rnd.nextDouble() - 0.5) * 3.5;
      v.w += (rnd.nextDouble() - 0.5) * 8;
    }
  }

  /// Avanza la simulazione: la gravità, fissa nel mondo, gira nella cella insieme al tubo.
  /// [gravita]: direzione verso il basso sullo schermo (di solito in giù; con l'inclinazione la dà il sensore).
  void passo(double dt, {Offset gravita = const Offset(0, 1)}) {
    dt = dt.clamp(0.0, 0.05);
    final co = math.cos(-tubo), si = math.sin(-tubo);
    final g = Offset(gravita.dx * co - gravita.dy * si, gravita.dx * si + gravita.dy * co) * 1.4;
    final damp = math.pow(0.35, dt).toDouble();
    for (final v in vetri) {
      v.v = (v.v + g * dt) * damp;
      v.p += v.v * dt;
      v.a += v.w * dt;
      v.w *= damp;
      final lim = 1 - v.r * 0.75;
      final d = v.p.distance;
      if (d > lim) {
        final nrm = v.p / d;
        v.p = nrm * lim;
        final vn = v.v.dx * nrm.dx + v.v.dy * nrm.dy;
        if (vn > 0) {
          final tang = v.v - nrm * vn;
          v.v = tang * 0.9 - nrm * vn * 0.25;
          // rotola lungo la parete
          v.w += (tang.dx * -nrm.dy + tang.dy * nrm.dx) / math.max(0.05, v.r) * 0.2;
        }
      }
    }
    // spinte morbide tra i vetri (si possono sovrapporre un poco, come nella cella vera)
    for (var i = 0; i < vetri.length; i++) {
      final a = vetri[i];
      for (var j = i + 1; j < vetri.length; j++) {
        final b = vetri[j];
        final dv = b.p - a.p;
        final min = (a.r + b.r) * 0.68;
        final d2 = dv.distanceSquared;
        if (d2 >= min * min || d2 == 0) continue;
        final d = math.sqrt(d2);
        final n = dv / d;
        final push = (min - d) * 0.5;
        a.p -= n * push;
        b.p += n * push;
        final rel = (b.v - a.v).dx * n.dx + (b.v - a.v).dy * n.dy;
        if (rel < 0) {
          a.v += n * rel * 0.5;
          b.v -= n * rel * 0.5;
        }
      }
    }
  }

  Color colore(int idx) => palette.isEmpty ? const Color(0xFF888888) : palette[idx % palette.length];
}

// ---------------------------------------------------------------------------
// Disegno: vetri attraversati dalla luce

Path _formaVetro(Vetro v) {
  switch (v.shape) {
    case 1:
      return Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: v.r * 0.8));
    case 2:
      return Path()
        ..moveTo(0, -v.r)
        ..quadraticBezierTo(v.r * 0.95, v.r * 0.2, 0, v.r)
        ..quadraticBezierTo(-v.r * 0.95, v.r * 0.2, 0, -v.r)
        ..close();
    case 3:
      return Path()
        ..addRRect(RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: v.r * 2, height: v.r * 0.42), Radius.circular(v.r * 0.21)));
    default:
      return Path()..addPolygon([for (final q in v.verts) q * v.r], true);
  }
}

Color _schiarisci(Color c, double t) => Color.lerp(c, const Color(0xFFFFFFFF), t)!;
Color _scurisci(Color c, double t) {
  final h = HSLColor.fromColor(c);
  return h.withLightness((h.lightness * (1 - t)).clamp(0.0, 1.0)).withSaturation((h.saturation + t * 0.3).clamp(0.0, 1.0)).toColor();
}

/// Un vetro (già traslato e ruotato). La luce arriva da dietro e un poco dall'alto a sinistra:
/// il centro è chiaro e trasparente, i bordi spessi sono più saturi, gli spigoli brillano.
void _vetro(Canvas c, Vetro v, Color col, double rotazioneLuce, {required bool luminoso}) {
  final path = _formaVetro(v);
  final r = v.r;
  final blend = luminoso ? BlendMode.multiply : BlendMode.srcOver;
  // direzione della luce nel riferimento del vetro (fissa sullo schermo)
  final la = -2.35 - v.a - rotazioneLuce;
  final luce = Offset(math.cos(la), math.sin(la));
  switch (v.shape) {
    case 1: // perlina: sfera di vetro
    case 2: // goccia
      final rr = v.shape == 1 ? r * 0.8 : r;
      c.drawPath(
          path,
          Paint()
            ..blendMode = blend
            ..shader = RadialGradient(
              center: Alignment(-luce.dx * 0.35, -luce.dy * 0.35),
              colors: [_schiarisci(col, 0.55), col, _scurisci(col, 0.55)],
              stops: const [0, 0.55, 1],
            ).createShader(Rect.fromCircle(center: Offset.zero, radius: rr)));
      // la luce che la sfera concentra sul lato opposto
      c.drawCircle(
          -luce * rr * 0.42,
          rr * 0.34,
          Paint()
            ..color = _schiarisci(col, 0.7).withValues(alpha: 0.55)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, rr * 0.18));
      // riflesso
      c.drawOval(
          Rect.fromCenter(center: luce * rr * 0.45, width: rr * 0.42, height: rr * 0.26),
          Paint()
            ..color = const Color(0xDDFFFFFF)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, rr * 0.05));
    case 3: // bastoncino: cilindro
      c.drawPath(
          path,
          Paint()
            ..blendMode = blend
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_scurisci(col, 0.5), _schiarisci(col, 0.5), col, _scurisci(col, 0.55)],
              stops: const [0, 0.32, 0.6, 1],
            ).createShader(Rect.fromCenter(center: Offset.zero, width: r * 2, height: r * 0.42)));
      c.drawLine(Offset(-r * 0.8, -r * 0.07), Offset(r * 0.8, -r * 0.07),
          Paint()
            ..color = const Color(0xBBFFFFFF)
            ..strokeWidth = r * 0.05
            ..strokeCap = StrokeCap.round);
    default: // scheggia di vetro piatto
      final b = path.getBounds();
      c.drawPath(
          path,
          Paint()
            ..blendMode = blend
            ..shader = RadialGradient(
              center: Alignment(luce.dx * 0.3, luce.dy * 0.3),
              radius: 0.75,
              colors: [_schiarisci(col, luminoso ? 0.35 : 0.2).withValues(alpha: 0.78), col.withValues(alpha: 0.86), _scurisci(col, 0.35)],
              stops: const [0, 0.6, 1],
            ).createShader(b));
      // spessore del bordo: più scuro e saturo
      c.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.12
            ..strokeJoin = StrokeJoin.round
            ..blendMode = blend
            ..color = _scurisci(col, 0.45).withValues(alpha: 0.7));
      // spigoli che catturano la luce
      final verts = [for (final q in v.verts) q * r];
      for (var i = 0; i < verts.length; i++) {
        final p0 = verts[i], p1 = verts[(i + 1) % verts.length];
        final e = p1 - p0;
        final n = Offset(-e.dy, e.dx) / math.max(1e-6, e.distance);
        final faccia = -(n.dx * luce.dx + n.dy * luce.dy);
        if (faccia <= 0.15) continue;
        c.drawLine(
            p0 + (p1 - p0) * 0.12 - n * r * 0.05,
            p1 - (p1 - p0) * 0.12 - n * r * 0.05,
            Paint()
              ..color = Color.fromRGBO(255, 255, 255, (faccia * 0.85).clamp(0.0, 0.85))
              ..strokeWidth = r * 0.045
              ..strokeCap = StrokeCap.round);
      }
  }
}

/// Contenuto della cella (raggio 1), nel riferimento del tubo.
void _cella(Canvas c, ScenaCaleido s, {required bool contorni, double rotazione = 0}) {
  final ink = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.006
    ..strokeJoin = StrokeJoin.round
    ..color = const Color(0xFF111111);
  if (!contorni) {
    final f = s.fondo.color;
    // vetro smerigliato illuminato da dietro: più chiaro al centro
    c.drawCircle(
        Offset.zero,
        1.2,
        Paint()
          ..shader = RadialGradient(
            colors: s.fondo.luminoso ? [_schiarisci(f, 0.6), f, _scurisci(f, 0.08)] : [_schiarisci(f, 0.08), f, f],
            stops: const [0, 0.6, 1],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1.2)));
  }
  final lum = s.fondo.luminoso;
  if (!contorni && !lum) {
    // al buio i vetri brillano: un alone sotto ciascuno
    for (final v in s.vetri) {
      c.drawCircle(
          v.p,
          v.r * 0.9,
          Paint()
            ..color = s.colore(v.colorIdx).withValues(alpha: 0.35)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, v.r * 0.5));
    }
  }
  for (final v in s.vetri) {
    c.save();
    c.translate(v.p.dx, v.p.dy);
    c.rotate(v.a);
    if (contorni) {
      c.drawPath(_formaVetro(v), ink);
    } else {
      _vetro(c, v, s.colore(v.colorIdx), rotazione, luminoso: lum);
    }
    c.restore();
  }
  for (final t in s.tratti) {
    if (t.pts.isEmpty) continue;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = contorni ? 0.008 : t.width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = contorni ? const Color(0xFF111111) : t.color.withValues(alpha: 0.85)
      ..blendMode = (!contorni && lum) ? BlendMode.multiply : BlendMode.srcOver;
    if (t.pts.length == 1) {
      c.drawCircle(t.pts.first, (contorni ? 0.008 : t.width) / 2, p..style = PaintingStyle.fill);
      continue;
    }
    final path = Path()..moveTo(t.pts.first.dx, t.pts.first.dy);
    for (final q in t.pts.skip(1)) {
      path.lineTo(q.dx, q.dy);
    }
    c.drawPath(path, p);
  }
}

/// Disegna il caleidoscopio in un cerchio di centro [center] e raggio [radius].
/// Lo spicchio di base viene disegnato una volta in un'immagine e poi ripetuto dagli specchi.
void paintCaleido(Canvas c, Offset center, double radius, ScenaCaleido s,
    {bool contorni = false, double rotazione = 0, double pixelRatio = 1}) {
  final n = s.spicchi;
  final w = 2 * math.pi / n;
  // riquadro dello spicchio di base (coordinate della cella)
  var minX = 0.0, maxX = 1.0, minY = 0.0, maxY = 0.0;
  for (var i = 0; i <= 12; i++) {
    final a = w * i / 12;
    minX = math.min(minX, math.cos(a));
    maxY = math.max(maxY, math.sin(a));
  }
  final box = Rect.fromLTRB(minX - 0.02, minY - 0.02, maxX + 0.02, maxY + 0.02);
  final scala = radius * pixelRatio;
  final wpx = math.max(1, (box.width * scala).ceil()), hpx = math.max(1, (box.height * scala).ceil());
  final rec = PictureRecorder();
  final pc = Canvas(rec);
  pc.scale(scala);
  pc.translate(-box.left, -box.top);
  _cella(pc, s, contorni: contorni, rotazione: rotazione);
  final pic = rec.endRecording();
  final img = pic.toImageSync(wpx, hpx);
  pic.dispose();

  final wedge = Path()
    ..moveTo(0, 0)
    ..arcTo(Rect.fromCircle(center: Offset.zero, radius: 1.002), -0.002, w + 0.004, false)
    ..close();
  c.save();
  c.translate(center.dx, center.dy);
  c.scale(radius);
  c.rotate(rotazione);
  if (contorni) {
    c.drawCircle(Offset.zero, 1, Paint()..color = const Color(0xFFFFFFFF));
  }
  final ip = Paint()..filterQuality = FilterQuality.medium;
  for (var k = 0; k < n; k++) {
    c.save();
    if (k.isEven) {
      c.rotate(k * w);
    } else {
      c.rotate((k + 1) * w);
      c.scale(1, -1);
    }
    c.clipPath(wedge);
    c.drawImageRect(img, Rect.fromLTWH(0, 0, wpx.toDouble(), hpx.toDouble()), box, ip);
    c.restore();
  }
  if (contorni) {
    c.drawCircle(
        Offset.zero,
        1,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.008
          ..color = const Color(0xFF111111));
  }
  c.restore();
  img.dispose();
}

/// Punto dello schermo riportato nello spicchio di base (coordinate della cella).
Offset piegaNelloSpicchio(Offset local, int spicchi) {
  final w = 2 * math.pi / spicchi;
  final d = local.distance;
  var a = math.atan2(local.dy, local.dx) % (2 * w);
  if (a < 0) a += 2 * w;
  if (a > w) a = 2 * w - a;
  return Offset(math.cos(a) * d, math.sin(a) * d);
}

// ---------------------------------------------------------------------------
// Tavolozze

class TavolozzaCaleido {
  final String nome;
  final List<Color> colori;
  const TavolozzaCaleido(this.nome, this.colori);
}

const kTavolozzeCaleido = <TavolozzaCaleido>[
  TavolozzaCaleido('Vetrata', [Color(0xFFB71C1C), Color(0xFF1565C0), Color(0xFFF9A825), Color(0xFF2E7D32), Color(0xFF6A1B9A), Color(0xFFEF6C00)]),
  TavolozzaCaleido('Pietre preziose', [Color(0xFF9B111E), Color(0xFF0F52BA), Color(0xFF50C878), Color(0xFF9966CC), Color(0xFFE0115F), Color(0xFFFFC87C)]),
  TavolozzaCaleido('Tramonto', [Color(0xFFFF6B35), Color(0xFFF7C59F), Color(0xFFEF476F), Color(0xFF9C2C77), Color(0xFFFFD166), Color(0xFF3D1E6D)]),
  TavolozzaCaleido('Mare', [Color(0xFF023E8A), Color(0xFF0096C7), Color(0xFF48CAE4), Color(0xFF90E0EF), Color(0xFF2A9D8F), Color(0xFFE9F5DB)]),
  TavolozzaCaleido('Pastelli', [Color(0xFFFFADAD), Color(0xFFFFD6A5), Color(0xFFFDFFB6), Color(0xFFCAFFBF), Color(0xFF9BF6FF), Color(0xFFBDB2FF)]),
  TavolozzaCaleido('Bosco', [Color(0xFF2D6A4F), Color(0xFF40916C), Color(0xFF95D5B2), Color(0xFF8B5E34), Color(0xFFDDA15E), Color(0xFF606C38)]),
  TavolozzaCaleido('Arcobaleno', [Color(0xFFE53935), Color(0xFFFB8C00), Color(0xFFFDD835), Color(0xFF43A047), Color(0xFF1E88E5), Color(0xFF8E24AA)]),
  TavolozzaCaleido('Autunno', [Color(0xFF9C2706), Color(0xFFD95D39), Color(0xFFF0A202), Color(0xFF7A4419), Color(0xFFC8553D), Color(0xFF588B8B)]),
  TavolozzaCaleido('Ghiaccio', [Color(0xFFE0FBFC), Color(0xFFC2DFE3), Color(0xFF9DB4C0), Color(0xFF5C6B73), Color(0xFF7FC8F8), Color(0xFFB8B8FF)]),
  TavolozzaCaleido('Fuoco', [Color(0xFFFFBA08), Color(0xFFFAA307), Color(0xFFF48C06), Color(0xFFE85D04), Color(0xFFD00000), Color(0xFF6A040F)]),
  TavolozzaCaleido('Lavanda', [Color(0xFF7B2CBF), Color(0xFF9D4EDD), Color(0xFFC77DFF), Color(0xFFE0AAFF), Color(0xFF5A189A), Color(0xFFFFC8DD)]),
  TavolozzaCaleido('Oro e blu', [Color(0xFF0B1D51), Color(0xFF1D3F8F), Color(0xFFD4AF37), Color(0xFFF5E6A8), Color(0xFF8C6D1F), Color(0xFF4A6FD3)]),
];

// ---------------------------------------------------------------------------
// Armonie di colore

enum Armonia {
  complementari('Complementari'),
  divise('Complementari divise'),
  triade('Triade'),
  tetrade('Tetrade'),
  analoghi('Analoghi'),
  monocromatica('Monocromatica');

  final String label;
  const Armonia(this.label);
}

List<Color> armonia(Color base, Armonia tipo) {
  final h = HSLColor.fromColor(base);
  Color hue(double dh, [double dl = 0, double ds = 0]) => h
      .withHue((h.hue + dh) % 360)
      .withLightness((h.lightness + dl).clamp(0.12, 0.9))
      .withSaturation((h.saturation + ds).clamp(0.15, 1.0))
      .toColor();
  return switch (tipo) {
    Armonia.complementari => [hue(0), hue(0, 0.2), hue(0, -0.18), hue(180), hue(180, 0.2), hue(180, -0.18)],
    Armonia.divise => [hue(0), hue(0, 0.2), hue(150), hue(150, 0.15), hue(210), hue(210, -0.15)],
    Armonia.triade => [hue(0), hue(120), hue(240), hue(0, 0.22), hue(120, -0.18), hue(240, 0.2)],
    Armonia.tetrade => [hue(0), hue(90), hue(180), hue(270), hue(0, 0.22), hue(180, -0.18)],
    Armonia.analoghi => [hue(-40), hue(-20), hue(0), hue(20), hue(40), hue(0, 0.25)],
    Armonia.monocromatica => [hue(0, -0.3), hue(0, -0.18), hue(0, -0.06), hue(0, 0.08), hue(0, 0.2, -0.1), hue(0, 0.32, -0.2)],
  };
}

/// Colori principali di un'immagine (k-medie sui pixel, dati RGBA).
List<Color> coloriDominanti(List<int> rgba, {int k = 6}) {
  final px = <List<double>>[];
  for (var i = 0; i + 3 < rgba.length; i += 4) {
    if (rgba[i + 3] < 128) continue;
    px.add([rgba[i].toDouble(), rgba[i + 1].toDouble(), rgba[i + 2].toDouble()]);
  }
  if (px.isEmpty) return const [];
  // centri iniziali: i pixel più lontani tra loro
  final centri = <List<double>>[px[px.length ~/ 2]];
  double dist(List<double> a, List<double> b) =>
      (a[0] - b[0]) * (a[0] - b[0]) + (a[1] - b[1]) * (a[1] - b[1]) + (a[2] - b[2]) * (a[2] - b[2]);
  while (centri.length < k) {
    var best = px.first;
    var bd = -1.0;
    for (var i = 0; i < px.length; i += 3) {
      final d = centri.map((c) => dist(c, px[i])).reduce(math.min);
      if (d > bd) {
        bd = d;
        best = px[i];
      }
    }
    centri.add(List.of(best));
  }
  final conta = List.filled(k, 0);
  for (var it = 0; it < 10; it++) {
    final somma = List.generate(k, (_) => [0.0, 0.0, 0.0]);
    conta.fillRange(0, k, 0);
    for (final p in px) {
      var bi = 0;
      var bd = double.infinity;
      for (var j = 0; j < k; j++) {
        final d = dist(p, centri[j]);
        if (d < bd) {
          bd = d;
          bi = j;
        }
      }
      somma[bi][0] += p[0];
      somma[bi][1] += p[1];
      somma[bi][2] += p[2];
      conta[bi]++;
    }
    for (var j = 0; j < k; j++) {
      if (conta[j] > 0) centri[j] = [somma[j][0] / conta[j], somma[j][1] / conta[j], somma[j][2] / conta[j]];
    }
  }
  final out = [
    for (var j = 0; j < k; j++)
      if (conta[j] > 0) Color.fromARGB(255, centri[j][0].round(), centri[j][1].round(), centri[j][2].round()),
  ];
  out.sort((a, b) => HSLColor.fromColor(a).hue.compareTo(HSLColor.fromColor(b).hue));
  return out;
}
