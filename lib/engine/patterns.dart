import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:ui' show Canvas, Color, Offset, Paint, Path, PaintingStyle, Rect, StrokeCap;

import 'package:flutter/foundation.dart';

import 'util.dart';

/// Motivi (pattern) per il secchiello e per i pennelli.
///
/// Ogni motivo è una mattonella in scala di grigi che si ripete senza giunture:
/// il bianco prende il colore scelto, il nero il «secondo colore». I motivi da foto
/// invece mantengono i propri colori.

const int kPatternTile = 256;

enum PatternFamily { geometrici, naturali, materiali, decorativi, personali }

extension PatternFamilyInfo on PatternFamily {
  String get label => switch (this) {
        PatternFamily.geometrici => 'Geometrici',
        PatternFamily.naturali => 'Naturali',
        PatternFamily.materiali => 'Tessuti e materiali',
        PatternFamily.decorativi => 'Decorativi',
        PatternFamily.personali => 'Da foto',
      };
}

/// Come scegliere il secondo colore.
enum PatternSecond { auto, chiaro, scuro, bianco, trasparente }

extension PatternSecondInfo on PatternSecond {
  String get label => switch (this) {
        PatternSecond.auto => 'Automatico',
        PatternSecond.chiaro => 'Più chiaro',
        PatternSecond.scuro => 'Più scuro',
        PatternSecond.bianco => 'Bianco',
        PatternSecond.trasparente => 'Trasparente',
      };
}

typedef _TileDraw = void Function(Canvas c, double t, Paint ink);

class PatternDef {
  final String id;
  final String name;
  final PatternFamily family;

  /// Lato della mattonella sul foglio, in pixel del disegno, a scala 1.
  final double size;

  /// Secondo colore usato in automatico.
  final PatternSecond second;
  final _TileDraw? _draw;

  /// Indice del generatore a pixel (motivi naturali), -1 se vettoriale.
  final int noise;

  /// Motivo da foto: file sul dispositivo (colori propri).
  final String? file;

  const PatternDef(this.id, this.name, this.family, this._draw,
      {this.size = 96, this.second = PatternSecond.bianco, this.noise = -1, this.file});

  bool get colored => file != null;
}

// ---------------------------------------------------------------- disegno

/// Disegna [f] ripetuto ai bordi, così la mattonella si ripete senza giunture.
void _wrap(Canvas c, double t, void Function(double dx, double dy) f) {
  for (final dx in [-t, 0.0, t]) {
    for (final dy in [-t, 0.0, t]) {
      c.save();
      c.translate(dx, dy);
      f(dx, dy);
      c.restore();
    }
  }
}

Paint _stroke(Paint ink, double w) => Paint()
  ..color = ink.color
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..isAntiAlias = true;

Path _star(Offset o, double r1, double r2, int n, double rot) {
  final p = Path();
  for (var i = 0; i < n * 2; i++) {
    final r = i.isEven ? r1 : r2;
    final a = rot + i * math.pi / n;
    final q = o + Offset(math.cos(a), math.sin(a)) * r;
    i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
  }
  return p..close();
}

Path _heart(Offset o, double s) {
  return Path()
    ..moveTo(o.dx, o.dy + s * 0.35)
    ..cubicTo(o.dx - s * 0.9, o.dy - s * 0.25, o.dx - s * 0.45, o.dy - s * 0.95, o.dx, o.dy - s * 0.45)
    ..cubicTo(o.dx + s * 0.45, o.dy - s * 0.95, o.dx + s * 0.9, o.dy - s * 0.25, o.dx, o.dy + s * 0.35)
    ..close();
}

Path _leafPath(Offset a, Offset b, double w) {
  final m = Offset.lerp(a, b, 0.5)!;
  final d = b - a;
  final n = Offset(-d.dy, d.dx) / d.distance * w;
  return Path()
    ..moveTo(a.dx, a.dy)
    ..quadraticBezierTo(m.dx + n.dx, m.dy + n.dy, b.dx, b.dy)
    ..quadraticBezierTo(m.dx - n.dx, m.dy - n.dy, a.dx, a.dy)
    ..close();
}

final List<PatternDef> kBuiltInPatterns = [
  // ------------------------------------------------------------ geometrici
  PatternDef('righe', 'Righe', PatternFamily.geometrici, (c, t, ink) {
    c.drawRect(Rect.fromLTWH(0, 0, t, t / 2), ink);
  }, size: 48),
  PatternDef('righe_sottili', 'Righine', PatternFamily.geometrici, (c, t, ink) {
    for (var i = 0; i < 4; i++) {
      c.drawRect(Rect.fromLTWH(0, i * t / 4, t, t / 16), ink);
    }
  }, size: 64),
  PatternDef('diagonali', 'Diagonali', PatternFamily.geometrici, (c, t, ink) {
    final p = _stroke(ink, t / 8);
    _wrap(c, t, (dx, dy) {
      c.drawLine(Offset(0, t), Offset(t, 0), p);
      c.drawLine(Offset(-t / 2, t / 2), Offset(t / 2, -t / 2), p);
      c.drawLine(Offset(t / 2, t * 1.5), Offset(t * 1.5, t / 2), p);
    });
  }, size: 48),
  PatternDef('quadretti', 'Quadretti', PatternFamily.geometrici, (c, t, ink) {
    final half = Paint()..color = ink.color.withAlpha(140);
    c.drawRect(Rect.fromLTWH(0, 0, t / 2, t), half);
    c.drawRect(Rect.fromLTWH(0, 0, t, t / 2), half);
    c.drawRect(Rect.fromLTWH(0, 0, t / 2, t / 2), ink);
  }, size: 56),
  PatternDef('scacchi', 'Scacchi', PatternFamily.geometrici, (c, t, ink) {
    c.drawRect(Rect.fromLTWH(0, 0, t / 2, t / 2), ink);
    c.drawRect(Rect.fromLTWH(t / 2, t / 2, t / 2, t / 2), ink);
  }, size: 64),
  PatternDef('pois', 'Pois', PatternFamily.geometrici, (c, t, ink) {
    _wrap(c, t, (dx, dy) {
      c.drawCircle(Offset(t / 4, t / 4), t / 7, ink);
      c.drawCircle(Offset(t * 3 / 4, t * 3 / 4), t / 7, ink);
    });
  }, size: 64),
  PatternDef('puntini', 'Puntini', PatternFamily.geometrici, (c, t, ink) {
    _wrap(c, t, (dx, dy) {
      for (var i = 0; i < 4; i++) {
        for (var j = 0; j < 4; j++) {
          c.drawCircle(Offset((i + 0.5) * t / 4 + (j.isOdd ? t / 8 : 0), (j + 0.5) * t / 4), t / 22, ink);
        }
      }
    });
  }, size: 64),
  PatternDef('rombi', 'Rombi', PatternFamily.geometrici, (c, t, ink) {
    _wrap(c, t, (dx, dy) {
      c.drawPath(
          Path()
            ..moveTo(t / 2, 0)
            ..lineTo(t, t / 2)
            ..lineTo(t / 2, t)
            ..lineTo(0, t / 2)
            ..close(),
          ink);
    });
    final l = _stroke(Paint()..color = const Color(0xFF000000), t / 40);
    c.drawLine(Offset.zero, Offset(t, t), l);
    c.drawLine(Offset(t, 0), Offset(0, t), l);
  }, size: 80),
  PatternDef('zigzag', 'Zig-zag', PatternFamily.geometrici, (c, t, ink) {
    final p = _stroke(ink, t / 7)..strokeJoin = ui.StrokeJoin.miter;
    for (final y in [t / 4, t * 3 / 4]) {
      _wrap(c, t, (dx, dy) {
        c.drawPath(
            Path()
              ..moveTo(-t / 2, y + t / 8)
              ..lineTo(0, y - t / 8)
              ..lineTo(t / 2, y + t / 8)
              ..lineTo(t, y - t / 8)
              ..lineTo(t * 1.5, y + t / 8),
            p);
      });
    }
  }, size: 64),
  PatternDef('esagoni', 'Nido d\'ape', PatternFamily.geometrici, (c, t, ink) {
    // Esagoni leggermente schiacciati: i lati combaciano sulla mattonella quadrata.
    final p = _stroke(ink, t / 22);
    Path hex(Offset o) => Path()
      ..moveTo(o.dx + t / 3, o.dy)
      ..lineTo(o.dx + t / 6, o.dy + t / 2)
      ..lineTo(o.dx - t / 6, o.dy + t / 2)
      ..lineTo(o.dx - t / 3, o.dy)
      ..lineTo(o.dx - t / 6, o.dy - t / 2)
      ..lineTo(o.dx + t / 6, o.dy - t / 2)
      ..close();
    for (final o in [Offset.zero, Offset(t / 2, t / 2), Offset(t, 0), Offset(0, t), Offset(t, t)]) {
      c.drawPath(hex(o), p);
    }
  }, size: 64),
  PatternDef('tratteggio', 'Tratteggio', PatternFamily.geometrici, (c, t, ink) {
    final p = _stroke(ink, t / 18);
    _wrap(c, t, (dx, dy) {
      for (var i = -1; i <= 1; i++) {
        c.drawLine(Offset(i * t / 2, t), Offset(i * t / 2 + t, 0), p);
        c.drawLine(Offset(i * t / 2, 0), Offset(i * t / 2 + t, t), p);
      }
    });
  }, size: 40),
  PatternDef('onde', 'Onde', PatternFamily.geometrici, (c, t, ink) {
    final p = _stroke(ink, t / 10);
    for (final y in [t / 4, t * 3 / 4]) {
      final path = Path()..moveTo(0, y);
      for (var x = 0.0; x <= t; x += 2) {
        path.lineTo(x, y + math.sin(x / t * 2 * math.pi) * t / 10);
      }
      c.drawPath(path, p);
    }
  }, size: 64),

  // -------------------------------------------------------------- naturali
  PatternDef('legno', 'Legno', PatternFamily.naturali, null, noise: 0, size: 220, second: PatternSecond.scuro),
  PatternDef('marmo', 'Marmo', PatternFamily.naturali, null, noise: 1, size: 260, second: PatternSecond.scuro),
  PatternDef('pietra', 'Pietra', PatternFamily.naturali, null, noise: 2, size: 200, second: PatternSecond.scuro),
  PatternDef('sabbia', 'Sabbia', PatternFamily.naturali, null, noise: 3, size: 160, second: PatternSecond.chiaro),
  PatternDef('nuvole', 'Nuvole', PatternFamily.naturali, null, noise: 4, size: 320, second: PatternSecond.chiaro),
  PatternDef('acqua', 'Acqua', PatternFamily.naturali, null, noise: 5, size: 220, second: PatternSecond.chiaro),
  PatternDef('pelliccia', 'Pelliccia', PatternFamily.naturali, null, noise: 6, size: 140, second: PatternSecond.scuro),
  PatternDef('foglie', 'Foglie', PatternFamily.naturali, (c, t, ink) {
    _wrap(c, t, (dx, dy) {
      final r2 = math.Random(4);
      for (var i = 0; i < 9; i++) {
        final o = Offset(r2.nextDouble() * t, r2.nextDouble() * t);
        final a = r2.nextDouble() * math.pi * 2;
        final l = t * (0.16 + r2.nextDouble() * 0.08);
        final tip = o + Offset(math.cos(a), math.sin(a)) * l;
        c.drawPath(_leafPath(o, tip, l * 0.35), ink);
        c.drawLine(o, tip, _stroke(Paint()..color = const Color(0xFF000000), t / 120));
      }
    });
  }, size: 140, second: PatternSecond.scuro),
  PatternDef('erba', 'Erba', PatternFamily.naturali, (c, t, ink) {
    _wrap(c, t, (dx, dy) {
      final r2 = math.Random(8);
      for (var i = 0; i < 40; i++) {
        final x = r2.nextDouble() * t, y = r2.nextDouble() * t;
        final h = t * (0.12 + r2.nextDouble() * 0.12);
        final bend = (r2.nextDouble() - 0.5) * h * 0.6;
        c.drawPath(
            Path()
              ..moveTo(x - t / 90, y)
              ..quadraticBezierTo(x + bend * 0.5, y - h * 0.6, x + bend, y - h)
              ..quadraticBezierTo(x + bend * 0.5 + t / 90, y - h * 0.6, x + t / 90, y)
              ..close(),
            ink);
      }
    });
  }, size: 120, second: PatternSecond.scuro),
  PatternDef('squame', 'Squame', PatternFamily.naturali, (c, t, ink) {
    final p = _stroke(ink, t / 24);
    final r = t / 4;
    _wrap(c, t, (dx, dy) {
      for (var row = 0; row < 4; row++) {
        for (var col = 0; col < 3; col++) {
          final x = col * t / 2 + (row.isOdd ? t / 4 : 0);
          final y = row * t / 4;
          c.drawArc(Rect.fromCircle(center: Offset(x, y), radius: r), 0, math.pi, false, p);
        }
      }
    });
  }, size: 64, second: PatternSecond.chiaro),

  // ------------------------------------------------------------- materiali
  PatternDef('mattoni', 'Mattoni', PatternFamily.materiali, (c, t, ink) {
    c.drawRect(Rect.fromLTWH(0, 0, t, t), ink);
    final m = _stroke(Paint()..color = const Color(0xFF000000), t / 22)..strokeCap = StrokeCap.butt;
    for (final y in [0.0, t / 2, t]) {
      c.drawLine(Offset(0, y), Offset(t, y), m);
    }
    for (final x in [0.0, t]) {
      c.drawLine(Offset(x, 0), Offset(x, t / 2), m);
    }
    c.drawLine(Offset(t / 2, t / 2), Offset(t / 2, t), m);
  }, size: 90, second: PatternSecond.chiaro),
  PatternDef('piastrelle', 'Piastrelle', PatternFamily.materiali, (c, t, ink) {
    c.drawRect(Rect.fromLTWH(0, 0, t, t), ink);
    final m = _stroke(Paint()..color = const Color(0xFF000000), t / 18)..strokeCap = StrokeCap.butt;
    for (final v in [0.0, t / 2, t]) {
      c.drawLine(Offset(0, v), Offset(t, v), m);
      c.drawLine(Offset(v, 0), Offset(v, t), m);
    }
  }, size: 110, second: PatternSecond.bianco),
  PatternDef('jeans', 'Jeans', PatternFamily.materiali, null, noise: 7, size: 90, second: PatternSecond.chiaro),
  PatternDef('maglia', 'Maglia', PatternFamily.materiali, (c, t, ink) {
    for (var col = 0; col < 4; col++) {
      for (var row = 0; row < 4; row++) {
        final x = col * t / 4, y = row * t / 4;
        final w = t / 8;
        c.drawPath(_leafPath(Offset(x + w, y + t / 4), Offset(x + w * 0.2, y), w * 0.45), ink);
        c.drawPath(_leafPath(Offset(x + w, y + t / 4), Offset(x + w * 1.8, y), w * 0.45), ink);
      }
    }
  }, size: 64, second: PatternSecond.scuro),
  PatternDef('tartan', 'Tartan', PatternFamily.materiali, (c, t, ink) {
    Paint a(int al) => Paint()..color = ink.color.withAlpha(al);
    c.drawRect(Rect.fromLTWH(0, t * 0.1, t, t * 0.3), a(110));
    c.drawRect(Rect.fromLTWH(t * 0.1, 0, t * 0.3, t), a(110));
    c.drawRect(Rect.fromLTWH(0, t * 0.62, t, t * 0.06), a(200));
    c.drawRect(Rect.fromLTWH(t * 0.62, 0, t * 0.06, t), a(200));
    c.drawRect(Rect.fromLTWH(0, t * 0.82, t, t * 0.02), a(255));
    c.drawRect(Rect.fromLTWH(t * 0.82, 0, t * 0.02, t), a(255));
    // Trama diagonale del tessuto.
    final d = _stroke(Paint()..color = const Color(0x22FFFFFF), t / 120);
    for (var i = -16; i < 16; i++) {
      c.drawLine(Offset(i * t / 16, t), Offset(i * t / 16 + t, 0), d);
    }
  }, size: 140, second: PatternSecond.chiaro),
  PatternDef('juta', 'Tela di juta', PatternFamily.materiali, (c, t, ink) {
    final r = math.Random(3);
    for (var i = 0; i < 8; i++) {
      for (var j = 0; j < 8; j++) {
        final over = (i + j).isEven;
        final rect = Rect.fromLTWH(i * t / 8 + t / 64, j * t / 8 + t / 64, t / 8 - t / 32, t / 8 - t / 32);
        c.drawRRect(ui.RRect.fromRectAndRadius(rect, ui.Radius.circular(t / 40)), Paint()..color = ink.color.withAlpha(over ? 255 : 170 + r.nextInt(40)));
      }
    }
  }, size: 48, second: PatternSecond.scuro),
  PatternDef('kraft', 'Carta kraft', PatternFamily.materiali, null, noise: 8, size: 200, second: PatternSecond.scuro),

  // ------------------------------------------------------------ decorativi
  PatternDef('stelle', 'Stelle', PatternFamily.decorativi, (c, t, ink) {
    _wrap(c, t, (dx, dy) {
      c.drawPath(_star(Offset(t / 4, t / 4), t / 7, t / 16, 5, -math.pi / 2), ink);
      c.drawPath(_star(Offset(t * 3 / 4, t * 3 / 4), t / 10, t / 24, 5, -math.pi / 2), ink);
    });
  }, size: 80),
  PatternDef('cuori', 'Cuori', PatternFamily.decorativi, (c, t, ink) {
    _wrap(c, t, (dx, dy) {
      c.drawPath(_heart(Offset(t / 4, t / 4), t / 7), ink);
      c.drawPath(_heart(Offset(t * 3 / 4, t * 3 / 4), t / 7), ink);
    });
  }, size: 80),
  PatternDef('fiori', 'Fiorellini', PatternFamily.decorativi, (c, t, ink) {
    void flower(Offset o, double r) {
      for (var i = 0; i < 5; i++) {
        final a = i * 2 * math.pi / 5;
        c.drawCircle(o + Offset(math.cos(a), math.sin(a)) * r, r * 0.62, ink);
      }
      c.drawCircle(o, r * 0.45, Paint()..color = const Color(0xFF000000));
    }

    _wrap(c, t, (dx, dy) {
      flower(Offset(t / 4, t / 4), t / 12);
      flower(Offset(t * 3 / 4, t * 3 / 4), t / 14);
    });
  }, size: 90),
  PatternDef('maiolica', 'Maiolica', PatternFamily.decorativi, (c, t, ink) {
    final p = _stroke(ink, t / 30);
    c.drawRect(Rect.fromLTWH(0, 0, t, t), p);
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 2;
      final tip = Offset(t / 2, t / 2) + Offset(math.cos(a), math.sin(a)) * t * 0.36;
      c.drawPath(_leafPath(Offset(t / 2, t / 2), tip, t * 0.11), ink);
      final cor = Offset(i < 2 ? 0 : t, i.isEven ? 0 : t);
      c.drawCircle(cor, t * 0.12, ink);
    }
    c.drawCircle(Offset(t / 2, t / 2), t * 0.06, Paint()..color = const Color(0xFF000000));
  }, size: 120),
  PatternDef('spirali', 'Spirali', PatternFamily.decorativi, (c, t, ink) {
    final p = _stroke(ink, t / 40);
    _wrap(c, t, (dx, dy) {
      for (final o in [Offset(t / 4, t / 4), Offset(t * 3 / 4, t * 3 / 4)]) {
        final path = Path()..moveTo(o.dx, o.dy);
        for (var a = 0.0; a < math.pi * 5; a += 0.15) {
          final r = a / (math.pi * 5) * t / 5;
          path.lineTo(o.dx + math.cos(a) * r, o.dy + math.sin(a) * r);
        }
        c.drawPath(path, p);
      }
    });
  }, size: 80),
  PatternDef('triangoli', 'Triangoli', PatternFamily.decorativi, (c, t, ink) {
    for (var row = 0; row < 2; row++) {
      final y = row * t / 2;
      for (var i = -1; i < 3; i++) {
        final x = i * t / 2 + (row.isOdd ? t / 4 : 0);
        c.drawPath(
            Path()
              ..moveTo(x, y + t / 2)
              ..lineTo(x + t / 4, y)
              ..lineTo(x + t / 2, y + t / 2)
              ..close(),
            ink);
      }
    }
  }, size: 64),
];


// ------------------------------------------------------- motivi a pixel

double _hash(int x, int y, int seed) {
  var h = x * 374761393 + y * 668265263 + seed * 2246822519;
  h = (h ^ (h >> 13)) * 1274126177;
  h = h ^ (h >> 16);
  return (h & 0xffffff) / 0xffffff;
}

/// Rumore liscio che si ripete con periodo [p] (in celle) su una mattonella.
double _vnoise(double x, double y, int p, int seed) {
  final xi = x.floor(), yi = y.floor();
  final fx = x - xi, fy = y - yi;
  double v(int a, int b) => _hash(a % p, b % p, seed);
  final sx = fx * fx * (3 - 2 * fx), sy = fy * fy * (3 - 2 * fy);
  final a = v(xi, yi) + (v(xi + 1, yi) - v(xi, yi)) * sx;
  final b = v(xi, yi + 1) + (v(xi + 1, yi + 1) - v(xi, yi + 1)) * sx;
  return a + (b - a) * sy;
}

/// Rumore frattale ripetibile: [u],[v] in 0..1 sulla mattonella.
double _fbm(double u, double v, int base, int oct, int seed, {int px = 1, int py = 1}) {
  var sum = 0.0, amp = 0.5, norm = 0.0;
  var p = base;
  for (var o = 0; o < oct; o++) {
    sum += amp * _vnoise(u * p * px, v * p * py, p, seed + o * 17);
    norm += amp;
    amp *= 0.5;
    p *= 2;
  }
  return sum / norm;
}

Uint8List _noiseTile(int kind) {
  const t = kPatternTile;
  final out = Uint8List(t * t * 4);
  for (var y = 0; y < t; y++) {
    for (var x = 0; x < t; x++) {
      final u = x / t, v = y / t;
      double l;
      switch (kind) {
        case 0: // legno: venature lunghe e fibre
          final bend = 0.35 * math.sin(u * math.pi * 2 + _fbm(u, v, 2, 3, 3) * 4) + _fbm(u, v, 1, 3, 4) * 0.8;
          final ring = (v * 6 + bend) % 1.0;
          final band = math.pow(ring, 2.5).toDouble();
          final fibre = _hash(x ~/ 28, y, 5) * 0.5 + _hash(x ~/ 9, y, 6) * 0.5;
          l = 0.82 - band * 0.55 - (fibre - 0.5) * 0.22;
          break;
        case 1: // marmo: venature sottili su fondo chiaro
          var turb = 0.0, amp = 0.5;
          for (var o = 0, p = 2; o < 5; o++, p *= 2) {
            turb += amp * (_vnoise(u * p, v * p, p, 11 + o) - 0.5).abs() * 2;
            amp *= 0.5;
          }
          final sv = math.sin((u + v * 2) * math.pi * 2 + turb * 7);
          final vein = math.pow(1 - sv.abs(), 14).toDouble();
          l = 0.95 - vein * 0.8 - (_fbm(u, v, 2, 4, 12) - 0.5) * 0.22;
          break;
        case 2: // pietra
          final n = _fbm(u, v, 4, 5, 21);
          l = (0.35 + (n - 0.5) * 1.6 + _hash(x, y, 7) * 0.18).clamp(0.0, 1.0);
          break;
        case 3: // sabbia
          l = 0.55 + (_fbm(u, v, 4, 3, 31) - 0.5) * 0.5 + (_hash(x, y, 13) - 0.5) * 0.6;
          break;
        case 4: // nuvole
          l = ((_fbm(u, v, 2, 6, 41) - 0.35) * 2.2).clamp(0.0, 1.0);
          break;
        case 5: // acqua: increspature
          final n = _fbm(u, v, 2, 4, 51);
          final s = math.sin((v * 10 + n * 3) * math.pi);
          l = 0.45 + 0.55 * math.pow(s.abs(), 3).toDouble();
          break;
        case 6: // pelliccia: fibre allungate
          final n = _fbm(u, v, 16, 3, 61, py: 1) * 0.6 + _fbm(u, v, 2, 3, 62) * 0.4;
          l = (0.2 + n * 1.0 + (_hash(x, y ~/ 5, 63) - 0.5) * 0.35).clamp(0.0, 1.0);
          break;
        case 7: // jeans: saia diagonale
          final tw = math.sin(((x + y) / t * 48) * math.pi * 2);
          l = 0.6 + tw * 0.18 + (_hash(x, y, 71) - 0.5) * 0.35 + (_fbm(u, v, 4, 3, 72) - 0.5) * 0.4;
          break;
        default: // carta kraft
          l = 0.6 + (_fbm(u, v, 4, 5, 81) - 0.5) * 0.5 + (_hash(x, y ~/ 3, 82) - 0.5) * 0.18;
      }
      final b = (l.clamp(0.0, 1.0) * 255).round();
      final o = (y * t + x) * 4;
      out[o] = b;
      out[o + 1] = b;
      out[o + 2] = b;
      out[o + 3] = 255;
    }
  }
  return out;
}

Map<int, Uint8List> _allNoise(int _) => {for (var k = 0; k <= 8; k++) k: _noiseTile(k)};

// --------------------------------------------------------------- libreria

/// Scelta corrente di motivo.
class PatternSpec {
  final String id;
  final double scale;
  final double angle;
  final PatternSecond second;
  const PatternSpec(this.id, {this.scale = 1, this.angle = 0, this.second = PatternSecond.auto});
}

class PatternLibrary {
  PatternLibrary._();
  static final PatternLibrary instance = PatternLibrary._();

  final Map<String, ui.Image> _tiles = {};
  final List<PatternDef> custom = [];
  Directory? _dir;

  List<PatternDef> get all => [...kBuiltInPatterns, ...custom];

  PatternDef? def(String id) {
    for (final d in all) {
      if (d.id == id) return d;
    }
    return null;
  }

  ui.Image? tile(String id) => _tiles[id];

  Future<void> init({Directory? dataDir}) async {
    if (_tiles.isNotEmpty) return;
    for (final d in kBuiltInPatterns) {
      final draw = d._draw;
      if (draw == null) continue;
      _tiles[d.id] = await renderImage(kPatternTile, kPatternTile, (c) {
        c.drawRect(const Rect.fromLTWH(0, 0, kPatternTile * 1.0, kPatternTile * 1.0), Paint()..color = const Color(0xFF000000));
        draw(c, kPatternTile.toDouble(), Paint()..color = const Color(0xFFFFFFFF));
      });
    }
    final raw = await compute(_allNoise, 0);
    for (final d in kBuiltInPatterns.where((d) => d.noise >= 0)) {
      _tiles[d.id] = await imageFromRgba(raw[d.noise]!, kPatternTile, kPatternTile);
    }
    if (dataDir != null) {
      _dir = Directory('${dataDir.path}/motivi');
      if (await _dir!.exists()) {
        final files = _dir!.listSync().whereType<File>().where((f) => f.path.endsWith('.png')).toList()
          ..sort((a, b) => a.path.compareTo(b.path));
        for (final f in files) {
          try {
            final img = await decodeImageBytes(await f.readAsBytes());
            final id = 'foto_${f.uri.pathSegments.last.replaceAll('.png', '')}';
            custom.add(PatternDef(id, 'Motivo ${custom.length + 1}', PatternFamily.personali, null, size: 300, file: f.path));
            _tiles[id] = img;
          } catch (_) {}
        }
      }
    }
  }

  /// Crea un motivo da una foto: un quadrato centrale ripetuto a specchio
  /// (così si ripete senza giunture).
  Future<PatternDef?> addFromImage(ui.Image src) async {
    final dir = _dir;
    if (dir == null) return null;
    if (!await dir.exists()) await dir.create(recursive: true);
    final side = math.min(src.width, src.height).toDouble();
    final srcRect = Rect.fromCenter(center: Offset(src.width / 2, src.height / 2), width: side, height: side);
    const half = 256.0;
    final img = await renderImage(512, 512, (c) {
      final p = Paint()..filterQuality = ui.FilterQuality.medium;
      for (final fx in [false, true]) {
        for (final fy in [false, true]) {
          c.save();
          c.translate(fx ? half * 2 : 0, fy ? half * 2 : 0);
          c.scale(fx ? -1 : 1, fy ? -1 : 1);
          c.drawImageRect(src, srcRect, const Rect.fromLTWH(0, 0, half, half), p);
          c.restore();
        }
      }
    });
    final png = await img.toByteData(format: ui.ImageByteFormat.png);
    if (png == null) return null;
    final name = DateTime.now().millisecondsSinceEpoch.toString();
    final f = File('${dir.path}/$name.png');
    await f.writeAsBytes(png.buffer.asUint8List(), flush: true);
    final d = PatternDef('foto_$name', 'Motivo ${custom.length + 1}', PatternFamily.personali, null, size: 300, file: f.path);
    custom.add(d);
    _tiles[d.id] = img;
    return d;
  }

  Future<void> remove(String id) async {
    final d = def(id);
    if (d?.file == null) return;
    custom.removeWhere((e) => e.id == id);
    _tiles.remove(id)?.dispose();
    try {
      await File(d!.file!).delete();
    } catch (_) {}
  }

  Color secondColor(PatternDef d, PatternSecond s, Color main) {
    final mode = s == PatternSecond.auto ? d.second : s;
    final hsl = _hsl(main);
    return switch (mode) {
      PatternSecond.chiaro => _fromHsl(hsl[0], hsl[1], (hsl[2] + 0.3).clamp(0.0, 0.97), main.a),
      PatternSecond.scuro => _fromHsl(hsl[0], hsl[1], (hsl[2] - 0.25).clamp(0.03, 1.0), main.a),
      PatternSecond.trasparente => const Color(0x00000000),
      _ => const Color(0xFFFFFFFF),
    };
  }

  /// Pennello per disegnare il motivo nel colore [main], ancorato all'origine del foglio.
  Paint? paint(PatternSpec spec, Color main) {
    final d = def(spec.id);
    final img = _tiles[spec.id];
    if (d == null || img == null) return null;
    final s = spec.scale * d.size / img.width;
    final a = spec.angle * math.pi / 180;
    final ca = math.cos(a) * s, sa = math.sin(a) * s;
    final m = Float64List.fromList([ca, sa, 0, 0, -sa, ca, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]);
    final p = Paint()
      ..shader = ui.ImageShader(img, ui.TileMode.repeated, ui.TileMode.repeated, m, filterQuality: ui.FilterQuality.medium);
    if (!d.colored) {
      final b = secondColor(d, spec.second, main);
      double ch(double v) => v * 255;
      final k = [
        (ch(main.r) - ch(b.r)) / 255, (ch(main.g) - ch(b.g)) / 255,
        (ch(main.b) - ch(b.b)) / 255, (ch(main.a) - ch(b.a)) / 255,
      ];
      p.colorFilter = ui.ColorFilter.matrix([
        k[0], 0, 0, 0, ch(b.r), //
        k[1], 0, 0, 0, ch(b.g),
        k[2], 0, 0, 0, ch(b.b),
        k[3], 0, 0, 0, ch(b.a),
      ]);
    }
    return p;
  }
}

List<double> _hsl(Color c) {
  final r = c.r, g = c.g, b = c.b;
  final mx = math.max(r, math.max(g, b)), mn = math.min(r, math.min(g, b));
  final l = (mx + mn) / 2;
  if (mx == mn) return [0, 0, l];
  final d = mx - mn;
  final s = l > 0.5 ? d / (2 - mx - mn) : d / (mx + mn);
  double h;
  if (mx == r) {
    h = ((g - b) / d + (g < b ? 6 : 0));
  } else if (mx == g) {
    h = (b - r) / d + 2;
  } else {
    h = (r - g) / d + 4;
  }
  return [h * 60, s, l];
}

Color _fromHsl(double h, double s, double l, double a) {
  final c = (1 - (2 * l - 1).abs()) * s;
  final x = c * (1 - ((h / 60) % 2 - 1).abs());
  final m = l - c / 2;
  final (r, g, b) = switch ((h / 60).floor() % 6) {
    0 => (c, x, 0.0),
    1 => (x, c, 0.0),
    2 => (0.0, c, x),
    3 => (0.0, x, c),
    4 => (x, 0.0, c),
    _ => (c, 0.0, x),
  };
  return Color.from(alpha: a, red: r + m, green: g + m, blue: b + m);
}
