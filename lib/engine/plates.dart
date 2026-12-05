import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';

/// Tavole del «Cours de dessin» di Charles Bargue con Jean-Léon Gérôme
/// (Parigi, Goupil & Cie, 1868-1871), in pubblico dominio.
const kPlateCredit = 'Tavole: Charles Bargue e Jean-Léon Gérôme, «Cours de dessin» (Parigi, 1868-1871), pubblico dominio.';

const kPlateNames = [
  'viso_costruzione', 'viso_valori', 'viso_finito', 'omero_costruzione', 'omero_finito',
  'tremezzi_costruzione', 'tremezzi_valori', 'tremezzi_finito', 'uomo_costruzione', 'uomo_finito',
  'profilo', 'acconciatura', 'occhi', 'nasi', 'bocche', 'orecchie',
  'ragazza', 'sorriso', 'bambino', 'giovane', 'berretto',
  'mani_profilo', 'mano_impugna', 'mano_indica', 'mano_tiene', 'piede_profilo', 'piede_tallone',
  'braccio_schema', 'braccio', 'gamba', 'statua', 'torso', 'statua_azione',
  'posa_china', 'posa_appoggio', 'posa_braccia',
];

final Map<String, ui.Image> _plates = {};

/// Carica le tavole dagli asset (una sola volta, all'avvio).
Future<void> loadPlates() async {
  for (final n in kPlateNames) {
    if (_plates.containsKey(n)) continue;
    try {
      final data = await rootBundle.load('assets/tavole/$n.jpg');
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      _plates[n] = (await codec.getNextFrame()).image;
    } catch (_) {
      // Tavola mancante: la lezione usa le illustrazioni disegnate.
    }
  }
}

ui.Image? plateImage(String name) => _plates[name];

/// Disegna la tavola [name] centrata nel riquadro 1000×1000 delle lezioni.
bool drawPlate(ui.Canvas c, String name, {ui.Rect box = const ui.Rect.fromLTWH(0, 0, 1000, 1000)}) {
  final img = _plates[name];
  if (img == null) return false;
  final k = math.min(box.width / img.width, box.height / img.height);
  final dst = ui.Rect.fromCenter(center: box.center, width: img.width * k, height: img.height * k);
  c.drawRect(dst.shift(const ui.Offset(0, 6)).inflate(2),
      ui.Paint()
        ..color = const ui.Color(0x33000000)
        ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 8));
  c.drawImageRect(img, ui.Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()), dst,
      ui.Paint()..filterQuality = ui.FilterQuality.medium);
  return true;
}
