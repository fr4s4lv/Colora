import 'dart:ui';

import 'textures.dart';

enum PaperType {
  white,
  ivory,
  drawing,
  watercolor,
  canvas,
  kraft,
  black,
  chalkboard,
  grid,
  lined,
  dotted,
  transparent,
}

extension PaperInfo on PaperType {
  String get label => switch (this) {
        PaperType.white => 'Bianco liscio',
        PaperType.ivory => 'Avorio',
        PaperType.drawing => 'Carta da disegno',
        PaperType.watercolor => 'Carta per acquerello',
        PaperType.canvas => 'Tela',
        PaperType.kraft => 'Carta kraft',
        PaperType.black => 'Cartoncino nero',
        PaperType.chalkboard => 'Lavagna',
        PaperType.grid => 'Quadretti',
        PaperType.lined => 'Righe',
        PaperType.dotted => 'Puntinata',
        PaperType.transparent => 'Trasparente',
      };

  Color get base => switch (this) {
        PaperType.white => const Color(0xFFFFFFFF),
        PaperType.ivory => const Color(0xFFFBF5E6),
        PaperType.drawing => const Color(0xFFFDFCF8),
        PaperType.watercolor => const Color(0xFFFCFAF3),
        PaperType.canvas => const Color(0xFFF3EDE0),
        PaperType.kraft => const Color(0xFFC9A57A),
        PaperType.black => const Color(0xFF1D1D1F),
        PaperType.chalkboard => const Color(0xFF24392F),
        PaperType.grid => const Color(0xFFFFFFFF),
        PaperType.lined => const Color(0xFFFFFFFF),
        PaperType.dotted => const Color(0xFFFFFFFF),
        PaperType.transparent => const Color(0x00000000),
      };

  bool get isDark => this == PaperType.black || this == PaperType.chalkboard;
}

/// Disegna lo sfondo carta nel rettangolo [r].
void paintPaper(Canvas c, Rect r, PaperType t, BrushTextures tex) {
  if (t == PaperType.transparent) {
    // Scacchiera di anteprima (non viene esportata).
    const sq = 32.0;
    final light = Paint()..color = const Color(0xFFFFFFFF);
    final dark = Paint()..color = const Color(0xFFE4E4E4);
    c.drawRect(r, light);
    for (double y = r.top; y < r.bottom; y += sq) {
      for (double x = r.left; x < r.right; x += sq) {
        if ((((x - r.left) / sq).floor() + ((y - r.top) / sq).floor()) % 2 == 0) {
          c.drawRect(Rect.fromLTWH(x, y, sq, sq), dark);
        }
      }
    }
    return;
  }
  c.drawRect(r, Paint()..color = t.base);
  const black = Color(0xFF000000);
  const white = Color(0xFFFFFFFF);
  switch (t) {
    case PaperType.ivory:
      tex.overlay(c, r, TextureKind.paper, const Color(0xFF7A6A4A), 0.10);
      break;
    case PaperType.drawing:
      tex.overlay(c, r, TextureKind.roughPaper, black, 0.07);
      tex.overlay(c, r, TextureKind.paper, black, 0.10);
      break;
    case PaperType.watercolor:
      tex.overlay(c, r, TextureKind.roughPaper, const Color(0xFF6B6250), 0.16);
      tex.overlay(c, r, TextureKind.watercolor, const Color(0xFF6B6250), 0.05);
      break;
    case PaperType.canvas:
      tex.overlay(c, r, TextureKind.canvasPaper, const Color(0xFF5A4A30), 0.22);
      break;
    case PaperType.kraft:
      tex.overlay(c, r, TextureKind.paper, const Color(0xFF4A3420), 0.30);
      tex.overlay(c, r, TextureKind.roughPaper, const Color(0xFF4A3420), 0.12);
      break;
    case PaperType.black:
      tex.overlay(c, r, TextureKind.paper, white, 0.05);
      break;
    case PaperType.chalkboard:
      tex.overlay(c, r, TextureKind.chalk, white, 0.05);
      tex.overlay(c, r, TextureKind.paper, white, 0.06);
      break;
    case PaperType.grid:
      _grid(c, r, 48, const Color(0xFF9EC3E6));
      break;
    case PaperType.lined:
      {
      final p = Paint()
        ..color = const Color(0xFF9EC3E6)
        ..strokeWidth = 2;
      for (double y = r.top + 120; y < r.bottom; y += 64) {
        c.drawLine(Offset(r.left, y), Offset(r.right, y), p);
      }
      c.drawLine(Offset(r.left + 140, r.top), Offset(r.left + 140, r.bottom),
          Paint()
            ..color = const Color(0xFFE57373)
            ..strokeWidth = 2.5);
      }
      break;
    case PaperType.dotted:
      {
      final p = Paint()..color = const Color(0xFFB0B7C3);
      for (double y = r.top + 24; y < r.bottom; y += 48) {
        for (double x = r.left + 24; x < r.right; x += 48) {
          c.drawCircle(Offset(x, y), 2.6, p);
        }
      }
      }
      break;
    default:
      break;
  }
}

void _grid(Canvas c, Rect r, double step, Color color) {
  final p = Paint()
    ..color = color
    ..strokeWidth = 1.5;
  for (double x = r.left; x <= r.right; x += step) {
    c.drawLine(Offset(x, r.top), Offset(x, r.bottom), p);
  }
  for (double y = r.top; y <= r.bottom; y += step) {
    c.drawLine(Offset(r.left, y), Offset(r.right, y), p);
  }
}
