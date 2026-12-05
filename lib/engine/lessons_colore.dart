import 'dart:math' as math;
import 'dart:ui';

import 'lesson_core.dart';

// =============================== COLORE ===============================

Color _hsv(double h, double s, double v) {
  h = h % 360;
  final c = v * s;
  final x = c * (1 - ((h / 60) % 2 - 1).abs());
  final m = v - c;
  final (r, g, b) = switch ((h / 60).floor()) {
    0 => (c, x, 0.0),
    1 => (x, c, 0.0),
    2 => (0.0, c, x),
    3 => (0.0, x, c),
    4 => (x, 0.0, c),
    _ => (c, 0.0, x),
  };
  return Color.fromARGB(255, ((r + m) * 255).round(), ((g + m) * 255).round(), ((b + m) * 255).round());
}

Path _sector(double cx, double cy, double r0, double r1, double a0, double a1) {
  final p = Path()..moveTo(cx + math.cos(a0) * r0, cy + math.sin(a0) * r0);
  p.lineTo(cx + math.cos(a0) * r1, cy + math.sin(a0) * r1);
  p.arcTo(Rect.fromCircle(center: Offset(cx, cy), radius: r1), a0, a1 - a0, false);
  p.lineTo(cx + math.cos(a1) * r0, cy + math.sin(a1) * r0);
  p.arcTo(Rect.fromCircle(center: Offset(cx, cy), radius: r0), a1, a0 - a1, false);
  return p..close();
}

// Tonalità del cerchio di Itten a 12 settori, partendo dal giallo in alto.
const _itten = [55.0, 40.0, 28.0, 12.0, 0.0, 330.0, 285.0, 250.0, 220.0, 190.0, 140.0, 85.0];

void _wheel(Canvas c, LessonInk k, {required bool primaries, bool secondaries = false, bool tertiaries = false}) {
  for (var i = 0; i < 12; i++) {
    final a0 = -math.pi / 2 - math.pi / 12 + i * math.pi / 6;
    final isP = i % 4 == 0, isS = i % 4 == 2;
    final show = (isP && primaries) || (isS && secondaries) || (!isP && !isS && tertiaries);
    final p = _sector(500, 500, 210, 380, a0, a0 + math.pi / 6);
    if (show) c.drawPath(p, k.fill(_hsv(_itten[i], 0.9, isP ? 0.95 : 0.9)));
    c.drawPath(p, k.t);
  }
}

final List<Lesson> kColore = [
  Lesson(
    id: 'cerchio',
    area: 'Colore',
    title: 'Il cerchio cromatico',
    subtitle: 'Primari, secondari, terziari',
    level: 'Base',
    minutes: 20,
    intro: 'Nel cerchio cromatico tradizionale (Itten) i tre primari giallo, rosso e blu si mescolano in secondari (arancio, viola, verde) '
        'e terziari. La posizione dei colori sul cerchio spiega quali stanno bene insieme e quali contrastano.',
    goals: ['Costruire il cerchio a 12 colori.', 'Capire primari, secondari e terziari.'],
    materials: 'Matite colorate o la sezione Colori di Pictura; un compasso o un piatto per il cerchio.',
    mistakes: ['Mescolare colori lontani nel cerchio: si ottengono grigi e marroni sporchi.'],
    exercises: ['Dipingere il cerchio usando solo tre colori primari.', 'Cercare in casa un oggetto per ciascuno dei 12 colori.'],
    steps: [
      LessonStep('Il cerchio diviso', 'Due cerchi concentrici divisi in dodici spicchi uguali.', (c, k) => _wheel(c, k, primaries: false), guide: true),
      LessonStep('I primari', 'Giallo in alto, rosso e blu ai vertici di un triangolo equilatero.', (c, k) {
        _wheel(c, k, primaries: true);
        poly(c, k.g, [500, 160, 794, 670, 206, 670], close: true);
      }),
      LessonStep('I secondari', 'A metà tra due primari: arancio (giallo + rosso), viola (rosso + blu), verde (blu + giallo).', (c, k) {
        _wheel(c, k, primaries: false, secondaries: true);
      }),
      LessonStep('I terziari', 'Tra un primario e un secondario: giallo-arancio, rosso-arancio, rosso-viola, blu-viola, blu-verde, giallo-verde.', (c, k) {
        _wheel(c, k, primaries: false, tertiaries: true);
        ci(c, k.l, 500, 500, 210);
        ci(c, k.l, 500, 500, 380);
      }),
    ],
  ),
  Lesson(
    id: 'armonie',
    area: 'Colore',
    title: 'Armonie e contrasti',
    subtitle: 'Complementari, analoghi, caldi e freddi',
    level: 'Intermedio',
    minutes: 25,
    intro: 'I complementari stanno uno di fronte all\'altro nel cerchio e accostati si esaltano a vicenda. '
        'Gli analoghi sono vicini e creano armonia. I colori caldi sembrano avanzare, i freddi allontanarsi.',
    goals: ['Riconoscere coppie complementari.', 'Usare gamme analoghe.', 'Sfruttare caldo e freddo per la profondità.'],
    materials: 'Matite colorate o pennarelli; fogli bianchi.',
    mistakes: ['Usare complementari in quantità uguali: uno dei due deve dominare.', 'Troppi colori saturi insieme.'],
    exercises: ['Colorare lo stesso disegno con una gamma calda e una fredda.', 'Fare un piccolo paesaggio con soli tre colori analoghi.'],
    steps: [
      LessonStep('Complementari', 'Giallo e viola, rosso e verde, blu e arancio: quadrati affiancati che vibrano.', (c, k) {
        final pairs = [[55.0, 285.0], [0.0, 140.0], [220.0, 28.0]];
        for (var i = 0; i < 3; i++) {
          c.drawRect(Rect.fromLTWH(140, 120 + i * 140.0, 160, 110), k.fill(_hsv(pairs[i][0], 0.9, 0.95)));
          c.drawRect(Rect.fromLTWH(300, 120 + i * 140.0, 160, 110), k.fill(_hsv(pairs[i][1], 0.85, 0.85)));
        }
      }),
      LessonStep('Analoghi', 'Tre o quattro colori vicini nel cerchio: dal giallo al verde, o dal rosso al viola.', (c, k) {
        for (var i = 0; i < 4; i++) {
          c.drawRect(Rect.fromLTWH(560 + i * 90.0, 120, 90, 180), k.fill(_hsv(60 + i * 30, 0.8, 0.85)));
          c.drawRect(Rect.fromLTWH(560 + i * 90.0, 330, 90, 180), k.fill(_hsv(0 - i * 25, 0.8, 0.85)));
        }
      }),
      LessonStep('Caldo e freddo', 'Lo stesso paesaggio: colline calde davanti e montagne fredde dietro danno profondità.', (c, k) {
        c.drawRect(const Rect.fromLTWH(140, 600, 720, 300), k.fill(_hsv(200, 0.25, 0.95)));
        c.drawPath(polyPath([140, 800, 300, 650, 420, 740, 560, 630, 720, 760, 860, 680, 860, 900, 140, 900], close: true), k.fill(_hsv(230, 0.35, 0.75)));
        c.drawPath(curvePath([140, 850, 350, 780, 560, 840, 860, 790, 860, 900, 140, 900], close: true), k.fill(_hsv(30, 0.75, 0.85)));
        c.drawRect(const Rect.fromLTWH(140, 600, 720, 300), k.l);
      }),
    ],
  ),
  Lesson(
    id: 'valori',
    area: 'Colore',
    title: 'Valore e saturazione',
    subtitle: 'Chiaro-scuro e intensità del colore',
    level: 'Intermedio',
    minutes: 25,
    intro: 'Ogni colore ha una tinta, un valore (quanto è chiaro o scuro) e una saturazione (quanto è intenso). '
        'Il valore è ciò che dà volume: un disegno con i valori giusti funziona anche in bianco e nero.',
    goals: ['Costruire una scala di valori.', 'Distinguere valore e saturazione.', 'Scegliere i colori per valore.'],
    materials: 'Matite colorate o la sezione Colori di Pictura.',
    mistakes: ['Pensare che il giallo e il blu abbiano lo stesso valore: il giallo puro è molto più chiaro.', 'Scurire aggiungendo nero: spegne il colore.'],
    exercises: ['Scala di sette valori con una sola matita.', 'Fotografare un disegno a colori e convertirlo in bianco e nero per controllare i valori.'],
    steps: [
      LessonStep('Scala dei grigi', 'Sette caselle dal bianco al nero, a passi uguali.', (c, k) {
        for (var i = 0; i < 7; i++) {
          final v = 1 - i / 6;
          c.drawRect(Rect.fromLTWH(115 + i * 110.0, 140, 110, 160), k.fill(_hsv(0, 0, v)));
        }
        c.drawRect(const Rect.fromLTWH(115, 140, 770, 160), k.l);
      }),
      LessonStep('Valori di un colore', 'Lo stesso blu schiarito e scurito: la tinta resta, cambia il valore.', (c, k) {
        for (var i = 0; i < 7; i++) {
          final t = i / 6;
          final col = t < 0.5 ? _hsv(220, 0.8 * (t * 2), 1.0 - 0.1 * t * 2) : _hsv(220, 0.8, 0.9 - (t - 0.5) * 1.5);
          c.drawRect(Rect.fromLTWH(115 + i * 110.0, 380, 110, 160), k.fill(col));
        }
        c.drawRect(const Rect.fromLTWH(115, 380, 770, 160), k.l);
      }),
      LessonStep('Saturazione', 'Lo stesso rosso dal più intenso al più spento, con lo stesso valore.', (c, k) {
        for (var i = 0; i < 7; i++) {
          c.drawRect(Rect.fromLTWH(115 + i * 110.0, 620, 110, 160), k.fill(_hsv(5, 0.9 - i * 0.13, 0.8)));
        }
        c.drawRect(const Rect.fromLTWH(115, 620, 770, 160), k.l);
      }),
    ],
  ),
  Lesson(
    id: 'volumecolore',
    area: 'Colore',
    title: 'Colorare con volume',
    subtitle: 'Luce calda, ombra fredda',
    level: 'Avanzato',
    minutes: 30,
    intro: 'Per dare volume con il colore non si usa il nero: l\'ombra di un colore si ottiene con la sua tinta più scura, '
        'spostata verso il complementare o verso un colore freddo; la luce si scalda leggermente.',
    goals: ['Costruire luce, mezzatinta e ombra con il colore.', 'Usare l\'ombra fredda e la luce riflessa colorata.'],
    materials: 'Matite colorate o la sezione Colori di Pictura; strumento pastello o acquerello.',
    mistakes: ['Ombre grigie o nere che sporcano il colore.', 'Colore uniforme senza variazioni.'],
    exercises: ['Colorare una mela rossa con tre tinte: luce arancio, rosso, ombra viola.', 'Colorare una sfera blu sopra un tavolo giallo, con il riflesso.'],
    steps: [
      LessonStep('La sfera a contorno', 'Una sfera, il piano d\'appoggio e la direzione della luce.', (c, k) {
        ci(c, k.l, 500, 470, 230);
        ln(c, k.g, 80, 700, 920, 700);
        dash(c, k.g, 120, 100, 330, 300);
      }),
      LessonStep('Il colore locale', 'Riempire con il colore proprio dell\'oggetto, qui un rosso.', (c, k) {
        ci(c, k.fill(_hsv(0, 0.8, 0.82)), 500, 470, 228);
      }),
      LessonStep('Luce calda', 'Sul lato illuminato un rosso-arancio più chiaro che sfuma.', (c, k) {
        c.drawCircle(const Offset(500, 470), 228,
            Paint()..shader = Gradient.radial(const Offset(410, 380), 220, [_hsv(18, 0.7, 1.0), _hsv(18, 0.7, 1.0).withAlpha(0)]));
      }),
      LessonStep('Ombra fredda', 'Sul lato in ombra un rosso scuro che tende al viola; luce riflessa più calda in basso.', (c, k) {
        c.drawCircle(const Offset(500, 470), 228,
            Paint()..shader = Gradient.radial(const Offset(390, 370), 360, [_hsv(340, 0.75, 0.6).withAlpha(0), _hsv(320, 0.7, 0.4)], [0.5, 1]));
        c.drawPath(ovPath(500, 680, 300, 50), Paint()..color = _hsv(25, 0.6, 0.9).withAlpha(90));
      }),
      LessonStep('Ombra portata e riflesso', 'L\'ombra sul piano è un viola-blu scuro; un piccolo riflesso bianco completa la sfera.', (c, k) {
        c.drawPath(ovPath(610, 722, 440, 64), Paint()..color = _hsv(260, 0.45, 0.35).withAlpha(150));
        ci(c, k.fill(const Color(0xFFFFFFFF)), 420, 380, 22);
      }),
    ],
  ),
];
