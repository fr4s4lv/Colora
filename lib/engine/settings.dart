import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

enum PenMode { auto, penOnly, any }

extension PenModeInfo on PenMode {
  String get label => switch (this) {
        PenMode.auto => 'Automatico (se uso la penna, il dito sposta il foglio)',
        PenMode.penOnly => 'Disegna solo la penna, il dito sposta e ingrandisce',
        PenMode.any => 'Disegnano dito e penna (due dita per spostare)',
      };
}

class AppSettings extends ChangeNotifier {
  final File _file;

  PenMode penMode = PenMode.auto;

  /// Esponente della curva di pressione (0.4 = morbida, 2 = dura).
  double pressureCurve = 1.0;

  /// Stabilizzatore del tratto (0 = nessuno, 0.85 = molto).
  double smoothing = 0.3;

  /// Soglia di luminosità sotto la quale un pixel è considerato linea.
  int lineThreshold = 170;

  /// Pixel di chiusura delle piccole aperture nelle linee.
  int gapClose = 1;

  /// Tolleranza del secchiello sui disegni senza linee (0–255).
  int fillTolerance = 40;

  /// In modalità guidata un tocco veloce colora tutta la zona.
  bool tapToFill = true;

  /// Lato massimo dei disegni (pixel).
  int maxSide = 2048;

  /// Tocco con due dita = annulla.
  bool twoFingerUndo = true;

  AppSettings(this._file);

  static Future<AppSettings> load(Directory dir) async {
    final s = AppSettings(File('${dir.path}/impostazioni.json'));
    try {
      if (await s._file.exists()) {
        final j = jsonDecode(await s._file.readAsString()) as Map<String, dynamic>;
        s.penMode = PenMode.values.firstWhere((m) => m.name == j['penMode'], orElse: () => PenMode.auto);
        s.pressureCurve = (j['pressureCurve'] as num?)?.toDouble() ?? 1.0;
        s.smoothing = (j['smoothing'] as num?)?.toDouble() ?? 0.3;
        s.lineThreshold = (j['lineThreshold'] as num?)?.toInt() ?? 170;
        s.gapClose = (j['gapClose'] as num?)?.toInt() ?? 1;
        s.fillTolerance = (j['fillTolerance'] as num?)?.toInt() ?? 40;
        s.tapToFill = (j['tapToFill'] as bool?) ?? true;
        s.maxSide = (j['maxSide'] as num?)?.toInt() ?? 2048;
        s.twoFingerUndo = (j['twoFingerUndo'] as bool?) ?? true;
      }
    } catch (_) {}
    return s;
  }

  Future<void> save() async {
    notifyListeners();
    try {
      await _file.writeAsString(jsonEncode({
        'penMode': penMode.name,
        'pressureCurve': pressureCurve,
        'smoothing': smoothing,
        'lineThreshold': lineThreshold,
        'gapClose': gapClose,
        'fillTolerance': fillTolerance,
        'tapToFill': tapToFill,
        'maxSide': maxSide,
        'twoFingerUndo': twoFingerUndo,
      }));
    } catch (_) {}
  }
}
