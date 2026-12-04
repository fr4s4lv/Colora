import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show compute;

import 'util.dart';

/// Texture procedurali (generate all'avvio, ripetibili a piastrella).
/// Per gli strumenti l'alfa indica la "copertura" (1 = il colore resta);
/// per le carte l'alfa indica quanto il pixel è scurito/marcato.
enum TextureKind {
  none,
  pencil,
  crayon,
  chalk,
  charcoal,
  canvas,
  watercolor,
  oil,
  paper,
  canvasPaper,
  roughPaper,
}

const int kTexSize = 256;

class BrushTextures {
  final Map<TextureKind, ui.Image> _imgs;
  final Map<TextureKind, Shader> _shaders = {};

  BrushTextures._(this._imgs);

  static Future<BrushTextures> create() async {
    final raw = await compute(_generateAll, kTexSize);
    final map = <TextureKind, ui.Image>{};
    for (final e in raw.entries) {
      map[TextureKind.values[e.key]] = await imageFromRgba(e.value, kTexSize, kTexSize);
    }
    return BrushTextures._(map);
  }

  double scaleOf(TextureKind k) {
    switch (k) {
      case TextureKind.pencil:
        return 1.6;
      case TextureKind.crayon:
        return 2.2;
      case TextureKind.chalk:
        return 2.6;
      case TextureKind.charcoal:
        return 2.0;
      case TextureKind.canvas:
      case TextureKind.canvasPaper:
        return 1.5;
      case TextureKind.watercolor:
        return 3.0;
      case TextureKind.oil:
        return 2.0;
      case TextureKind.paper:
        return 1.5;
      case TextureKind.roughPaper:
        return 2.0;
      case TextureKind.none:
        return 1.0;
    }
  }

  Shader? shader(TextureKind k) {
    if (k == TextureKind.none) return null;
    final cached = _shaders[k];
    if (cached != null) return cached;
    final img = _imgs[k];
    if (img == null) return null;
    final s = scaleOf(k);
    final m = Float64List(16);
    m[0] = s;
    m[5] = s;
    m[10] = 1;
    m[15] = 1;
    final sh = ImageShader(img, TileMode.repeated, TileMode.repeated, m, filterQuality: FilterQuality.medium);
    _shaders[k] = sh;
    return sh;
  }

  /// Paint che "buca" il livello corrente secondo la texture (BlendMode.dstIn).
  Paint maskPaint(TextureKind k) {
    final p = Paint()..blendMode = BlendMode.dstIn;
    final sh = shader(k);
    if (sh != null) p.shader = sh;
    return p;
  }

  /// Sovrappone una texture colorata (per le carte).
  void overlay(Canvas c, Rect r, TextureKind k, Color color, double alpha) {
    final sh = shader(k);
    if (sh == null) return;
    c.drawRect(
      r,
      Paint()
        ..shader = sh
        ..colorFilter = ColorFilter.mode(color, BlendMode.srcIn)
        ..color = Color.fromRGBO(0, 0, 0, alpha),
    );
  }
}

// ---------------------------------------------------------------------------
// Generazione (eseguita in un isolate separato)

int _hash(int x, int y, int seed) {
  var h = (x * 374761393 + y * 668265263 + seed * 982451653) & 0xffffffff;
  h = ((h ^ (h >> 13)) * 1274126177) & 0xffffffff;
  h = h ^ (h >> 16);
  return h;
}

double _rnd(int x, int y, int seed) => (_hash(x, y, seed) & 0xffff) / 65535.0;

double _vnoise(double u, double v, int px, int py, int seed) {
  final x0 = u.floor();
  final y0 = v.floor();
  final fx = u - x0;
  final fy = v - y0;
  final sx = fx * fx * (3 - 2 * fx);
  final sy = fy * fy * (3 - 2 * fy);
  final ax = x0 % px, bx = (x0 + 1) % px;
  final ay = y0 % py, by = (y0 + 1) % py;
  final a = _rnd(ax, ay, seed), b = _rnd(bx, ay, seed);
  final c = _rnd(ax, by, seed), d = _rnd(bx, by, seed);
  final top = a + (b - a) * sx;
  final bot = c + (d - c) * sx;
  return top + (bot - top) * sy;
}

double _fbm(int x, int y, int size, int cellsX, int cellsY, int oct, int seed) {
  double sum = 0, amp = 1, norm = 0;
  var cx = cellsX, cy = cellsY;
  for (var o = 0; o < oct; o++) {
    sum += amp * _vnoise(x * cx / size, y * cy / size, cx, cy, seed + o * 17);
    norm += amp;
    amp *= 0.5;
    cx *= 2;
    cy *= 2;
  }
  return sum / norm;
}

Map<int, Uint8List> _generateAll(int size) {
  final out = <int, Uint8List>{};

  Uint8List make(double Function(int x, int y) f) {
    final px = Uint8List(size * size * 4);
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        final a = f(x, y).clamp(0.0, 1.0);
        px[(y * size + x) * 4 + 3] = (a * 255).round();
      }
    }
    return px;
  }

  // Matita: grana fine, copertura alta con piccoli vuoti.
  out[TextureKind.pencil.index] = make((x, y) {
    final v = _fbm(x, y, size, 32, 32, 3, 11);
    final f = _rnd(x, y, 7);
    return (0.55 * v + 0.45 * f - 0.22) * 2.3;
  });

  // Pastello a cera: vuoti più grandi (dente della carta).
  out[TextureKind.crayon.index] = make((x, y) {
    final v = _fbm(x, y, size, 16, 16, 3, 23);
    final f = _rnd(x, y, 3);
    return smoothstep(0.30, 0.58, 0.8 * v + 0.2 * f);
  });

  // Gessetto: macchie irregolari e polverose.
  out[TextureKind.chalk.index] = make((x, y) {
    final v = _fbm(x, y, size, 8, 8, 4, 31);
    final f = _rnd(x, y, 5);
    return smoothstep(0.38, 0.62, 0.65 * v + 0.35 * f);
  });

  // Carboncino: venature allungate.
  out[TextureKind.charcoal.index] = make((x, y) {
    final v = _fbm(x, y, size, 4, 32, 3, 41);
    final f = _rnd(x, y, 9);
    return smoothstep(0.28, 0.62, 0.7 * v + 0.3 * f);
  });

  // Tela (per pittura): trama incrociata.
  double weave(int x, int y) {
    final wx = 0.5 + 0.5 * math.sin(x * 2 * math.pi / 8);
    final wy = 0.5 + 0.5 * math.sin(y * 2 * math.pi / 8);
    final cross = ((x ~/ 8) + (y ~/ 8)) % 2 == 0 ? wx : wy;
    return cross * 0.8 + _rnd(x, y, 13) * 0.2;
  }

  out[TextureKind.canvas.index] = make((x, y) => 0.45 + 0.6 * weave(x, y));
  out[TextureKind.canvasPaper.index] = make((x, y) => (1 - weave(x, y)) * 0.9);

  // Acquerello: variazioni morbide di pigmento.
  out[TextureKind.watercolor.index] = make((x, y) {
    final v = _fbm(x, y, size, 4, 4, 4, 51);
    return 0.45 + 0.75 * v;
  });

  // Olio: pennellate con leggere striature.
  out[TextureKind.oil.index] = make((x, y) {
    final v = _fbm(x, y, size, 2, 24, 3, 61);
    return 0.7 + 0.5 * v;
  });

  // Carta: puntini e fibre leggere (scurimento).
  out[TextureKind.paper.index] = make((x, y) {
    final v = _fbm(x, y, size, 32, 32, 3, 71);
    final f = _rnd(x, y, 17);
    return smoothstep(0.55, 0.95, 0.6 * v + 0.4 * f);
  });

  // Carta ruvida: grana più marcata.
  out[TextureKind.roughPaper.index] = make((x, y) {
    final v = _fbm(x, y, size, 16, 16, 4, 81);
    return smoothstep(0.45, 0.85, v);
  });

  return out;
}
