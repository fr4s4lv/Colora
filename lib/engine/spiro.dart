import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'util.dart';

/// Simulatore di Spirografo: una ruota dentata rotola senza strisciare
/// lungo il bordo dentato di un pezzo fisso; la penna infilata in uno dei
/// fori della ruota traccia la curva.
///
/// Tutte le misure interne sono in "denti" (1 = passo di un dente).

enum SpiroShape { circle, stadium, triangle, square, oval }

class SpiroPiece {
  final String name;
  final int teeth;
  final SpiroShape shape;
  final bool inside;
  final String group;
  const SpiroPiece(this.name, this.teeth, this.shape, {this.inside = false, required this.group});
}

/// Ruote del set originale (Kenner / Denys Fisher).
const List<int> kWheelTeeth = [24, 30, 32, 36, 40, 42, 45, 48, 50, 52, 56, 60, 63, 64, 72, 75, 80, 84];

final List<SpiroPiece> kFixedPieces = [
  const SpiroPiece('Anello 144/96 · interno (96)', 96, SpiroShape.circle, inside: true, group: 'Anelli'),
  const SpiroPiece('Anello 144/96 · esterno (144)', 144, SpiroShape.circle, group: 'Anelli'),
  const SpiroPiece('Anello 150/105 · interno (105)', 105, SpiroShape.circle, inside: true, group: 'Anelli'),
  const SpiroPiece('Anello 150/105 · esterno (150)', 150, SpiroShape.circle, group: 'Anelli'),
  const SpiroPiece('Barra 144', 144, SpiroShape.stadium, group: 'Barre'),
  const SpiroPiece('Barra 150', 150, SpiroShape.stadium, group: 'Barre'),
  for (final t in kWheelTeeth) SpiroPiece('Ruota $t (fissa)', t, SpiroShape.circle, group: 'Ruote fisse'),
  const SpiroPiece('Triangolo 174', 174, SpiroShape.triangle, group: 'Super Spirograph'),
  const SpiroPiece('Quadrato 224', 224, SpiroShape.square, group: 'Super Spirograph'),
  const SpiroPiece('Ovale 150', 150, SpiroShape.oval, group: 'Super Spirograph'),
];

class TrackSample {
  final double x, y, theta;
  const TrackSample(this.x, this.y, this.theta);
}

/// Bordo del pezzo fisso, campionato a passo costante (lunghezza = denti).
class SpiroTrack {
  final double length;
  final Float64List xs, ys, th;
  final int n;

  SpiroTrack._(this.length, this.xs, this.ys, this.th, this.n);

  factory SpiroTrack.build(SpiroShape shape, int teeth) {
    final raw = _outline(shape);
    final m = raw.length;
    final cum = Float64List(m + 1);
    for (var i = 0; i < m; i++) {
      cum[i + 1] = cum[i] + (raw[(i + 1) % m] - raw[i]).distance;
    }
    final total = cum[m];
    final k = teeth / total;
    final n = math.max(teeth * 8, 400);
    final xs = Float64List(n), ys = Float64List(n), th = Float64List(n);
    var j = 0;
    for (var i = 0; i < n; i++) {
      final target = i / n * total;
      while (j < m - 1 && cum[j + 1] < target) {
        j++;
      }
      final seg = cum[j + 1] - cum[j];
      final t = seg > 0 ? (target - cum[j]) / seg : 0.0;
      final a = raw[j], b = raw[(j + 1) % m];
      xs[i] = (a.dx + (b.dx - a.dx) * t) * k;
      ys[i] = (a.dy + (b.dy - a.dy) * t) * k;
    }
    double? prev;
    for (var i = 0; i < n; i++) {
      final dx = xs[(i + 1) % n] - xs[(i - 1 + n) % n];
      final dy = ys[(i + 1) % n] - ys[(i - 1 + n) % n];
      var a = math.atan2(dy, dx);
      if (prev != null) {
        while (a - prev > math.pi) {
          a -= 2 * math.pi;
        }
        while (a - prev < -math.pi) {
          a += 2 * math.pi;
        }
      }
      th[i] = a;
      prev = a;
    }
    return SpiroTrack._(teeth.toDouble(), xs, ys, th, n);
  }

  TrackSample at(double s) {
    final laps = (s / length).floor();
    final u = s - laps * length;
    final f = u / length * n;
    final fi = f.floor();
    final i = fi % n;
    final t = f - fi;
    final i2 = (i + 1) % n;
    final x = xs[i] + (xs[i2] - xs[i]) * t;
    final y = ys[i] + (ys[i2] - ys[i]) * t;
    final t0 = th[i];
    final t1 = i2 == 0 ? th[0] + 2 * math.pi : th[i2];
    return TrackSample(x, y, t0 + (t1 - t0) * t + laps * 2 * math.pi);
  }

  /// Raggio approssimativo (per disegnare e posizionare).
  double get maxRadius {
    double r = 0;
    for (var i = 0; i < n; i++) {
      r = math.max(r, math.sqrt(xs[i] * xs[i] + ys[i] * ys[i]));
    }
    return r;
  }
}

List<Offset> _outline(SpiroShape shape) {
  switch (shape) {
    case SpiroShape.circle:
      return [
        for (var i = 0; i < 720; i++) Offset(math.cos(2 * math.pi * i / 720), math.sin(2 * math.pi * i / 720))
      ];
    case SpiroShape.oval:
      return [
        for (var i = 0; i < 720; i++)
          Offset(1.5 * math.cos(2 * math.pi * i / 720), 0.9 * math.sin(2 * math.pi * i / 720))
      ];
    case SpiroShape.stadium:
      return _roundedPolygon(const [Offset(-1.6, 0), Offset(1.6, 0)], 0.45);
    case SpiroShape.triangle:
      return _roundedPolygon([
        for (final a in [90.0, 210.0, 330.0]) Offset(math.cos(a * math.pi / 180), math.sin(a * math.pi / 180))
      ], 0.35);
    case SpiroShape.square:
      return _roundedPolygon(const [Offset(1, -1), Offset(1, 1), Offset(-1, 1), Offset(-1, -1)], 0.4);
  }
}

List<Offset> _roundedPolygon(List<Offset> verts, double rho, {int perArc = 60, int seg = 60}) {
  final k = verts.length;
  final pts = <Offset>[];
  Offset nrm(Offset a, Offset b) {
    final d = b - a;
    final l = d.distance;
    return Offset(d.dy / l, -d.dx / l);
  }

  for (var i = 0; i < k; i++) {
    final prev = verts[(i - 1 + k) % k], v = verts[i], next = verts[(i + 1) % k];
    final nIn = nrm(prev, v), nOut = nrm(v, next);
    final a1 = math.atan2(nIn.dy, nIn.dx);
    var a2 = math.atan2(nOut.dy, nOut.dx);
    while (a2 < a1) {
      a2 += 2 * math.pi;
    }
    for (var j = 0; j <= perArc; j++) {
      final a = a1 + (a2 - a1) * j / perArc;
      pts.add(v + Offset(math.cos(a), math.sin(a)) * rho);
    }
    for (var j = 1; j < seg; j++) {
      final t = j / seg;
      pts.add(Offset.lerp(v, next, t)! + nOut * rho);
    }
  }
  return pts;
}

/// Stato completo dello Spirografo sul foglio.
class SpiroRig {
  int fixedIndex = 0;
  int wheelTeeth = 52;
  int hole = 8;

  /// Pixel per dente.
  double pitch = 30;

  /// Posizione del pezzo fisso (coordinate del disegno).
  Offset center = Offset.zero;

  /// Rotazione del pezzo fisso (radianti).
  double rotation = 0;

  /// Posizione corrente lungo il bordo (denti).
  double s = 0;

  /// Rotazione iniziale della ruota (radianti) per cambiare il punto di partenza della penna.
  double phase = 0;

  final Map<int, SpiroTrack> _tracks = {};

  SpiroPiece get fixed => kFixedPieces[fixedIndex];

  SpiroTrack get track => _tracks.putIfAbsent(fixedIndex, () => SpiroTrack.build(fixed.shape, fixed.teeth));

  double get r => wheelTeeth / (2 * math.pi);
  double get side => fixed.inside ? -1 : 1;

  bool wheelFits(int teeth) => !fixed.inside || teeth <= fixed.teeth - 12;

  /// Fori della ruota: una spirale fitta dal bordo verso il centro, come nelle
  /// ruote originali (le più grandi hanno qualche decina di fori).
  /// Restituisce le distanze dal centro, in denti.
  static List<double> holesFor(int teeth) => _holeLayout(teeth).$1;

  static final Map<int, (List<double>, List<double>)> _layouts = {};

  static (List<double>, List<double>) _holeLayout(int teeth) => _layouts.putIfAbsent(teeth, () {
        final r = teeth / (2 * math.pi);
        final dist = <double>[];
        final ang = <double>[];
        var a = 0.0;
        for (var d = r - 1.25; d >= 0.45; d -= 0.36) {
          dist.add(d);
          ang.add(a);
          // passo angolare tale che fori vicini restino distanziati (~0,9 denti)
          a += math.max(0.35, 0.9 / d);
        }
        if (dist.isEmpty) {
          dist.add(r * 0.5);
          ang.add(0);
        }
        return (dist, ang);
      });

  List<double> get holes => holesFor(wheelTeeth);
  double get holeDistance => holes[hole.clamp(0, holes.length - 1)];

  void ensureValid() {
    if (!wheelFits(wheelTeeth)) {
      wheelTeeth = kWheelTeeth.lastWhere(wheelFits, orElse: () => kWheelTeeth.first);
    }
    hole = hole.clamp(0, holes.length - 1);
  }

  Offset map(double x, double y) {
    final c = math.cos(rotation), sn = math.sin(rotation);
    return center + Offset((x * c - y * sn) * pitch, (x * sn + y * c) * pitch);
  }

  double mapAngle(double a) => a + rotation;

  /// Centro della ruota e angolo di rotazione nella posizione [u].
  ({Offset center, double angle}) wheelAt(double u) {
    final t = track.at(u);
    final nx = math.sin(t.theta), ny = -math.cos(t.theta);
    final cx = t.x + nx * side * r;
    final cy = t.y + ny * side * r;
    final ang = t.theta + side * u / r + phase;
    return (center: map(cx, cy), angle: mapAngle(ang));
  }

  /// Angolo del foro [i] sulla ruota: i fori sono disposti a spirale,
  /// dal bordo verso il centro, come nelle ruote originali.
  double holeAngle(int i) {
    final a = _holeLayout(wheelTeeth).$2;
    return a[i.clamp(0, a.length - 1)];
  }

  /// Posizione (coordinate del disegno) del foro [i] con la ruota in [u].
  Offset holePosition(int i, double u, [({Offset center, double angle})? w]) {
    final wh = w ?? wheelAt(u);
    final hs = holes;
    final d = hs[i.clamp(0, hs.length - 1)] * pitch;
    final a = wh.angle + holeAngle(i);
    return wh.center + Offset(math.cos(a) * d, math.sin(a) * d);
  }

  Offset penAt(double u) => holePosition(hole, u);

  /// Dente del pezzo fisso a contatto con la ruota.
  int toothAt(double u) {
    final t = fixed.teeth;
    final v = u.round() % t;
    return v < 0 ? v + t : v;
  }

  /// Giri attorno al pezzo fisso necessari perché la figura si chiuda.
  int get laps => wheelTeeth ~/ gcd(fixed.teeth, wheelTeeth);

  /// Numero di "petali" della figura.
  int get lobes => fixed.teeth ~/ gcd(fixed.teeth, wheelTeeth);

  double get closingLength => laps * track.length;

  /// Lunghezza in denti di un tratto di ~2,5 px della penna, per campionare.
  double get step {
    final penSpeed = 1 + holeDistance / r; // movimento della penna per dente, in denti
    return (2.5 / pitch) / penSpeed;
  }
}
