import 'dart:math' as math;
import 'dart:ui';

import 'lesson_core.dart';
import 'plates.dart';
import 'portrait.dart';

// =============================== RITRATTO ===============================

/// Contorno della testa frontale (uovo capovolto con mascella).
Path _headPath(double cx, double top, double w, double h) {
  final hw = w / 2;
  return Path()
    ..moveTo(cx, top)
    ..cubicTo(cx + hw * 0.7, top, cx + hw, top + h * 0.2, cx + hw, top + h * 0.45)
    ..cubicTo(cx + hw, top + h * 0.62, cx + hw * 0.88, top + h * 0.74, cx + hw * 0.62, top + h * 0.88)
    ..cubicTo(cx + hw * 0.4, top + h * 0.99, cx + hw * 0.15, top + h, cx, top + h)
    ..cubicTo(cx - hw * 0.15, top + h, cx - hw * 0.4, top + h * 0.99, cx - hw * 0.62, top + h * 0.88)
    ..cubicTo(cx - hw * 0.88, top + h * 0.74, cx - hw, top + h * 0.62, cx - hw, top + h * 0.45)
    ..cubicTo(cx - hw, top + h * 0.2, cx - hw * 0.7, top, cx, top)
    ..close();
}

/// Viso frontale completo (usato anche per le espressioni).
/// [mood]: 0 neutro, 1 gioia, 2 tristezza, 3 sorpresa, 4 rabbia.
void _face(Canvas c, LessonInk k, double cx, double cy, double s, {int mood = 0, bool hair = true, bool shade = false}) {
  final top = cy - 300 * s, h = 600 * s, w = 440 * s;
  c.drawPath(_headPath(cx, top, w, h), k.b);
  final eyeY = cy;
  final ew = 92 * s;
  // occhi
  if (mood == 3) {
    ci(c, k.l, cx - 88 * s, eyeY, 30 * s);
    ci(c, k.l, cx + 88 * s, eyeY, 30 * s);
    ci(c, k.solid, cx - 88 * s, eyeY, 12 * s);
    ci(c, k.solid, cx + 88 * s, eyeY, 12 * s);
  } else if (mood == 1) {
    curve(c, k.l, [cx - 132 * s, eyeY + 4 * s, cx - 88 * s, eyeY - 18 * s, cx - 44 * s, eyeY + 4 * s]);
    curve(c, k.l, [cx + 44 * s, eyeY + 4 * s, cx + 88 * s, eyeY - 18 * s, cx + 132 * s, eyeY + 4 * s]);
    curve(c, k.t, [cx - 125 * s, eyeY + 22 * s, cx - 88 * s, eyeY + 30 * s, cx - 52 * s, eyeY + 22 * s]);
    curve(c, k.t, [cx + 52 * s, eyeY + 22 * s, cx + 88 * s, eyeY + 30 * s, cx + 125 * s, eyeY + 22 * s]);
  } else {
    eye(c, k, cx - 88 * s, eyeY, ew, left: true);
    eye(c, k, cx + 88 * s, eyeY, ew, left: false);
  }
  // sopracciglia
  final by = eyeY - 50 * s;
  switch (mood) {
    case 2:
      k.taper(c, [cx - 140 * s, by + 10 * s, cx - 90 * s, by + 2 * s, cx - 45 * s, by - 18 * s], 12 * s);
      k.taper(c, [cx + 45 * s, by - 18 * s, cx + 90 * s, by + 2 * s, cx + 140 * s, by + 10 * s], 12 * s);
      break;
    case 3:
      k.taper(c, [cx - 140 * s, by - 10 * s, cx - 90 * s, by - 34 * s, cx - 45 * s, by - 22 * s], 12 * s);
      k.taper(c, [cx + 45 * s, by - 22 * s, cx + 90 * s, by - 34 * s, cx + 140 * s, by - 10 * s], 12 * s);
      break;
    case 4:
      k.taper(c, [cx - 140 * s, by - 16 * s, cx - 90 * s, by - 2 * s, cx - 40 * s, by + 16 * s], 14 * s);
      k.taper(c, [cx + 40 * s, by + 16 * s, cx + 90 * s, by - 2 * s, cx + 140 * s, by - 16 * s], 14 * s);
      break;
    default:
      k.taper(c, [cx - 140 * s, by + 6 * s, cx - 95 * s, by - 12 * s, cx - 45 * s, by - 4 * s], 12 * s);
      k.taper(c, [cx + 45 * s, by - 4 * s, cx + 95 * s, by - 12 * s, cx + 140 * s, by + 6 * s], 12 * s);
  }
  // naso
  final ny = cy + 135 * s;
  curve(c, k.l, [cx - 22 * s, ny - 4 * s, cx, ny + 8 * s, cx + 22 * s, ny - 4 * s]);
  curve(c, k.l, [cx - 44 * s, ny - 18 * s, cx - 50 * s, ny, cx - 28 * s, ny + 6 * s]);
  curve(c, k.l, [cx + 44 * s, ny - 18 * s, cx + 50 * s, ny, cx + 28 * s, ny + 6 * s]);
  curve(c, k.t, [cx - 20 * s, cy + 15 * s, cx - 24 * s, cy + 80 * s, cx - 40 * s, ny - 22 * s]);
  // bocca
  final my = cy + 200 * s;
  switch (mood) {
    case 1:
      curve(c, k.b, [cx - 75 * s, my - 10 * s, cx, my + 30 * s, cx + 75 * s, my - 10 * s]);
      curve(c, k.t, [cx - 55 * s, my + 18 * s, cx, my + 48 * s, cx + 55 * s, my + 18 * s]);
      break;
    case 2:
      curve(c, k.b, [cx - 60 * s, my + 16 * s, cx, my - 6 * s, cx + 60 * s, my + 16 * s]);
      break;
    case 3:
      ov(c, k.b, cx, my + 8 * s, 52 * s, 64 * s);
      break;
    case 4:
      curve(c, k.b, [cx - 62 * s, my + 8 * s, cx - 20 * s, my, cx + 20 * s, my, cx + 62 * s, my + 8 * s]);
      ln(c, k.t, cx - 30 * s, my + 2 * s, cx - 30 * s, my + 12 * s);
      break;
    default:
      curve(c, k.b, [cx - 62 * s, my, cx - 25 * s, my - 4 * s, cx, my + 2 * s, cx + 25 * s, my - 4 * s, cx + 62 * s, my]);
      curve(c, k.t, [cx - 56 * s, my - 2 * s, cx - 18 * s, my - 26 * s, cx, my - 18 * s, cx + 18 * s, my - 26 * s, cx + 56 * s, my - 2 * s]);
      curve(c, k.t, [cx - 44 * s, my + 10 * s, cx, my + 38 * s, cx + 44 * s, my + 10 * s]);
  }
  // orecchie
  curve(c, k.l, [cx - w / 2 + 2 * s, cy - 40 * s, cx - w / 2 - 30 * s, cy - 30 * s, cx - w / 2 - 32 * s, cy + 50 * s, cx - w / 2 + 6 * s, cy + 125 * s]);
  curve(c, k.l, [cx + w / 2 - 2 * s, cy - 40 * s, cx + w / 2 + 30 * s, cy - 30 * s, cx + w / 2 + 32 * s, cy + 50 * s, cx + w / 2 - 6 * s, cy + 125 * s]);
  if (hair) {
    final hp = Path()
      ..moveTo(cx - w / 2 - 6 * s, cy - 20 * s)
      ..cubicTo(cx - w / 2 - 40 * s, top - 150 * s, cx + w / 2 + 40 * s, top - 150 * s, cx + w / 2 + 6 * s, cy - 20 * s)
      ..cubicTo(cx + w / 2 - 20 * s, top + 120 * s, cx + 60 * s, top + 80 * s, cx - 30 * s, top + 100 * s)
      ..cubicTo(cx - 120 * s, top + 120 * s, cx - w / 2 + 10 * s, top + 140 * s, cx - w / 2 - 6 * s, cy - 20 * s)
      ..close();
    c.drawPath(hp, k.l);
    k.hatch(c, hp, angle: -1.2, gap: 12 * s, width: 2, strength: 0.55);
  }
  if (shade) {
    final head = _headPath(cx, top, w, h);
    k.tone(c, head, Offset(cx + w / 2, cy), Offset(cx + w * 0.1, cy), strength: 0.45);
    k.tone(c, ovPath(cx, cy + 250 * s, 160 * s, 60 * s), Offset(cx, cy + 255 * s), Offset(cx, cy + 220 * s), strength: 0.35);
  }
}

Path _profilePath() => curvePath([
      470, 140, 600, 150, 660, 230, 680, 330, 700, 380, 718, 450, 700, 470, 712, 520, 745, 560, 710, 585, 712, 610,
      700, 625, 706, 650, 690, 700, 640, 730, 560, 720,
    ]);

/// Disegna sul «foglio» a destra nella lezione dal vivo.
void _onSheet(Canvas c, void Function() draw) {
  c.save();
  c.translate(290, 150);
  c.scale(0.7);
  draw();
  c.restore();
}

Path _vivoHead() => curvePath([400, 300, 520, 180, 700, 190, 760, 330, 770, 450, 730, 560, 640, 640, 540, 630, 450, 540, 400, 420], close: true);

Path _vivoHair() => curvePath([390, 420, 370, 230, 500, 120, 700, 130, 800, 260, 780, 380, 720, 260, 580, 230, 470, 280], close: true);

final List<Lesson> kRitratto = [
  Lesson(
    id: 'viso',
    area: 'Ritratto',
    title: 'Il viso di fronte',
    subtitle: 'Proporzioni e linee guida',
    level: 'Base',
    minutes: 40,
    intro: 'Un volto credibile nasce dalle proporzioni, non dai dettagli. Si costruisce la testa con poche linee guida, '
        'poi si collocano occhi, naso, bocca e orecchie nelle posizioni giuste e infine si dà volume con l\'ombra.',
    goals: [
      'Costruire la testa frontale con le linee guida.',
      'Collocare gli elementi del viso secondo le proporzioni classiche.',
      'Dare volume con un chiaroscuro leggero.',
    ],
    tips: [
      'Gli occhi stanno a metà altezza della testa, non in alto come spesso si crede.',
      'Fronte, naso e parte bassa del viso sono tre terzi quasi uguali.',
      'Controllare le distanze confrontandole tra loro, non a occhio.',
    ],
    mistakes: [
      'Occhi troppo in alto e fronte troppo piccola.',
      'Naso disegnato con due linee lunghe: bastano punta, narici e un\'ombra.',
      'Collo troppo sottile: è largo quasi quanto la mascella.',
    ],
    exercises: [
      'Disegnare solo le linee guida di dieci teste in pochi minuti.',
      'Fotografarsi allo specchio e verificare le proporzioni sul proprio volto.',
    ],
    plate: 'viso_finito',
    practicePlate: 'viso_finito',
    steps: [
      LessonStep.tavola(
        'Lo schema a linee dritte',
        'Nella tavola di Bargue la testa si costruisce con pochi segmenti dritti, senza curve: prima la sagoma generale (testa, collo, busto), '
            'poi l\'asse verticale e la linea degli occhi, che cade a metà della testa. Le sopracciglia, la base del naso e la bocca sono solo tacche orizzontali. '
            'Copiare lo schema misurando ogni segmento rispetto all\'altezza della testa.',
        'viso_costruzione',
        tip: 'I segmenti dritti costringono a vedere gli angoli reali della forma: le curve si aggiungono solo alla fine.',
      ),
      LessonStep.tavola(
        'Le masse d\'ombra',
        'Prima di sfumare si stabiliscono tre valori: la luce (la carta), il mezzo tono e l\'ombra. Le ombre della testa sono forme precise: '
            'le orbite, il lato del naso, sotto il naso e sotto il labbro, il piano laterale del volto e la grande ombra della mandibola sul collo.',
        'viso_valori',
        tip: 'Socchiudere gli occhi guardando il modello: i dettagli spariscono e restano solo queste masse.',
      ),
      LessonStep.tavola(
        'Il modellato finito',
        'Dentro le masse si sfuma il passaggio fra luce e ombra (il mezzo tono), si scuriscono gli accenti (narici, angolo della bocca, attaccatura dell\'orecchio) '
            'e si lascia la luce piena sulla fronte, sul dorso del naso e sullo zigomo. Le linee di costruzione spariscono sotto il chiaroscuro.',
        'viso_finito',
      ),
      LessonStep.tavola(
        'Un secondo modello: lo schema',
        'La testa di Omero è più complessa per barba e capelli, ma il metodo non cambia: un poligono per la sagoma, l\'asse, le linee orizzontali '
            'e poche linee che dividono le masse di barba e capelli.',
        'omero_costruzione',
      ),
      LessonStep.tavola(
        'Omero finito',
        'Barba e capelli non si disegnano pelo per pelo: si trattano come grandi ciocche, ognuna con un lato in luce e uno in ombra. '
            'Le ombre più scure stanno negli incavi tra le ciocche e sotto la barba.',
        'omero_finito',
      ),
    ],
  ),
  Lesson(
    id: 'profilo',
    area: 'Ritratto',
    title: 'Il viso di profilo',
    subtitle: 'Fronte, naso, labbra e mento',
    level: 'Intermedio',
    minutes: 40,
    intro: 'Di profilo la testa è più lunga che larga di fronte: il cranio si estende all\'indietro. '
        'Le linee guida orizzontali restano le stesse della vista frontale, mentre i dettagli diventano una sagoma.',
    goals: [
      'Costruire il cranio di profilo con cerchio e mascella.',
      'Disegnare la sagoma di fronte, naso, labbra e mento.',
      'Collocare l\'orecchio dietro la metà della testa.',
    ],
    mistakes: [
      'Cranio troppo piccolo dietro: la nuca sporge molto oltre l\'orecchio.',
      'Occhio a mandorla intera: di profilo l\'occhio è un triangolo.',
      'Orecchio troppo avanti: sta subito dietro la metà della testa.',
    ],
    exercises: [
      'Disegnare cinque profili di persone diverse da fotografie.',
      'Confrontare un profilo maschile e uno femminile: mento, naso, arcata.',
    ],
    plate: 'profilo',
    practicePlate: 'profilo',
    steps: [
      LessonStep(
        'Cranio e mascella',
        'Disegnare un cerchio per il cranio; dal lato del viso scendere con la linea della mascella fino al mento, '
            'che si trova sotto il cerchio di circa metà del suo diametro.',
        (c, k) {
          ci(c, k.g, 470, 380, 230);
          curve(c, k.g, [640, 520, 660, 640, 600, 720, 500, 690, 430, 600]);
        },
        guide: true,
      ),
      LessonStep(
        'Le linee orizzontali',
        'Le stesse linee della vista frontale: sopracciglia, occhi, base del naso, bocca e mento.',
        (c, k) {
          for (final y in [380.0, 420.0, 540.0, 600.0, 715.0]) {
            dash(c, k.g, 420, y, 760, y, on: 9, off: 9);
          }
          dash(c, k.g, 470, 150, 470, 760);
        },
        guide: true,
      ),
      LessonStep(
        'La sagoma del volto',
        'Seguire la sagoma: fronte leggermente inclinata, incavo alla radice del naso, naso che sporge, '
            'labbra appena dietro la punta del naso e mento arretrato.',
        (c, k) => c.drawPath(_profilePath(), k.b),
      ),
      LessonStep(
        'Occhio, sopracciglio e orecchio',
        'L\'occhio di profilo è un triangolo aperto verso il naso, arretrato rispetto alla radice del naso. '
            'L\'orecchio sta dietro la verticale centrale, tra la linea degli occhi e la base del naso.',
        (c, k) {
          poly(c, k.l, [640, 410, 600, 420, 640, 432]);
          ci(c, k.solid, 625, 421, 6);
          k.taper(c, [580, 382, 630, 372, 672, 384], 11);
          curve(c, k.b, [440, 400, 410, 410, 400, 470, 415, 530, 445, 540]);
          curve(c, k.t, [432, 425, 418, 470, 432, 515]);
        },
      ),
      LessonStep(
        'Nuca, collo e capelli',
        'Il collo parte obliquo: davanti sotto il mento, dietro sotto la nuca. I capelli seguono la forma del cranio con ciocche a curva.',
        (c, k) {
          curve(c, k.l, [600, 725, 595, 800, 610, 900]);
          curve(c, k.l, [330, 600, 360, 700, 350, 900]);
          final hp = curvePath([680, 300, 640, 170, 470, 140, 300, 220, 250, 380, 290, 560, 340, 620, 380, 520, 430, 380, 520, 300, 610, 300], close: true);
          c.drawPath(hp, k.l);
          for (var i = 0; i < 6; i++) {
            k.taper(c, [620 - i * 50.0, 190 + i * 10.0, 520 - i * 40.0, 220 + i * 30.0, 430 - i * 25.0, 330 + i * 45.0], 7);
          }
        },
      ),
      LessonStep(
        'Le ombre',
        'Con luce frontale, ombreggiare la parte dietro la guancia, sotto la mascella e la massa dei capelli.',
        (c, k) {
          k.hatch(c, curvePath([450, 560, 520, 620, 600, 720, 520, 700, 450, 640], close: true), gap: 10, strength: 0.5);
          k.tone(c, curvePath([680, 300, 640, 170, 470, 140, 300, 220, 250, 380, 290, 560, 340, 620], close: true),
              const Offset(260, 400), const Offset(560, 250), strength: 0.5);
        },
      ),
      LessonStep.tavola(
        'Il modello di Bargue',
        'Il profilo finito: l\'orecchio dietro la metà della testa, l\'ombra che separa il piano frontale da quello laterale, il collo che parte obliquo. Copiare la tavola con la griglia è il miglior esercizio per fissare queste proporzioni.',
        'profilo',
      ),
      LessonStep.tavola(
        'Un profilo femminile',
        'Un profilo più delicato: fronte e naso quasi in linea, labbra morbide, capelli raccolti trattati come masse con riflessi di luce.',
        'acconciatura',
      ),
    ],
  ),
  Lesson(
    id: 'tremezzi',
    area: 'Ritratto',
    title: 'Il viso di tre quarti',
    subtitle: 'La testa che ruota',
    level: 'Avanzato',
    minutes: 45,
    intro: 'Nella vista di tre quarti la testa è ruotata: l\'asse centrale diventa una curva che segue la forma del volto, '
        'la metà più lontana si restringe e il naso si sovrappone alla guancia.',
    goals: [
      'Ruotare le linee guida sulla superficie della testa.',
      'Restringere la metà lontana del volto.',
      'Gestire le sovrapposizioni (naso, zigomo).',
    ],
    mistakes: [
      'Occhi della stessa larghezza: quello lontano è più stretto.',
      'Asse centrale dritto: è una curva che passa per la radice del naso, la punta e il mento.',
    ],
    exercises: [
      'Disegnare la stessa testa ruotata in cinque posizioni, da frontale a profilo.',
      'Disegnare una sfera con le linee guida e ruotarla prima di aggiungere i lineamenti.',
    ],
    plate: 'tremezzi_finito',
    practicePlate: 'tremezzi_finito',
    steps: [
      LessonStep.tavola(
        'Lo schema in rotazione',
        'Nella vista di tre quarti l\'asse centrale si piega seguendo la forma del volto e le linee degli occhi e della bocca restano perpendicolari ad esso. '
            'La metà lontana del viso si restringe: l\'occhio lontano è più stretto e in parte coperto dalla radice del naso.',
        'tremezzi_costruzione',
      ),
      LessonStep.tavola(
        'Le masse di luce e ombra',
        'La luce arriva da un lato: tutta la parte girata dall\'altra parte è un\'unica massa d\'ombra. Dentro la luce si distinguono solo pochi mezzi toni.',
        'tremezzi_valori',
      ),
      LessonStep.tavola(
        'Il modellato finito',
        'Le palpebre abbassate, le guance e il mento sono piani morbidi: si passa dalla luce all\'ombra con gradazioni lente, '
            'mentre il bordo dell\'ombra sul collo e sotto i capelli è più netto.',
        'tremezzi_finito',
      ),
      LessonStep.tavola(
        'Un volto maschile: lo schema',
        'Lo stesso metodo su un volto più spigoloso: i piani si leggono meglio, ogni cambio di direzione della forma diventa un segmento.',
        'uomo_costruzione',
      ),
      LessonStep.tavola(
        'Il volto maschile finito',
        'Con la luce radente l\'ombra disegna la struttura: orbita, zigomo, solco della guancia, barba. Si confronti ogni ombra con il segmento dello schema che la delimita.',
        'uomo_finito',
      ),
    ],
  ),
  Lesson(
    id: 'occhi',
    area: 'Ritratto',
    title: 'Gli occhi',
    subtitle: 'Palpebre, iride, ciglia, sopracciglio',
    level: 'Base',
    minutes: 30,
    intro: 'L\'occhio è una sfera coperta in parte dalle palpebre. Pensarlo così aiuta a disegnare curve corrette, '
        'a mettere le ombre al posto giusto e a non farlo sembrare piatto.',
    goals: [
      'Disegnare la mandorla e le palpebre con il loro spessore.',
      'Rendere iride e riflesso in modo credibile.',
      'Disegnare ciglia e sopracciglio con tratti naturali.',
    ],
    tips: [
      'L\'iride non è mai un cerchio intero: la palpebra superiore ne copre sempre una parte.',
      'Il riflesso di luce va nella stessa posizione in entrambi gli occhi.',
    ],
    mistakes: [
      'Contornare il bianco dell\'occhio con una linea scura uniforme.',
      'Ciglia tutte uguali e dritte come un pettine.',
      'Bianco dell\'occhio bianchissimo: in realtà è in leggera ombra sotto la palpebra.',
    ],
    exercises: [
      'Disegnare lo stesso occhio che guarda a sinistra, a destra, in alto e in basso.',
      'Disegnare il proprio occhio allo specchio a grandezza doppia.',
    ],
    plate: 'occhi',
    practicePlate: 'occhi',
    steps: [
      LessonStep(
        'La sfera e la mandorla',
        'Disegnare un cerchio leggero per il bulbo; sopra, la mandorla: palpebra superiore più arcuata e alta verso l\'interno, '
            'inferiore più piatta. L\'angolo interno (verso il naso) è più basso e arrotondato.',
        (c, k) {
          ci(c, k.g, 500, 480, 200);
          c.drawPath(eyeShape(500, 490, 520, left: true), k.b);
        },
      ),
      LessonStep(
        'Iride e pupilla',
        'Il centro dell\'iride è un po\' sopra la metà dell\'occhio. Disegnare un cerchio grande tagliato dalla palpebra superiore e la pupilla al centro.',
        (c, k) {
          c.save();
          c.clipPath(eyeShape(500, 490, 520, left: true));
          ci(c, k.l, 505, 455, 118);
          c.restore();
          ci(c, k.solid, 505, 455, 48);
        },
      ),
      LessonStep(
        'Raggi e riflesso',
        'Tratteggiare l\'iride con raggi dal centro verso l\'esterno, più scura sul bordo e sotto la palpebra. Il riflesso resta bianco.',
        (c, k) {
          c.save();
          c.clipPath(eyeShape(500, 490, 520, left: true));
          for (var i = 0; i < 48; i++) {
            final a = i * math.pi / 24;
            c.drawLine(pol(505, 455, 52, a), pol(505, 455, 112, a + 0.05), k.t);
          }
          ci(c, k.l, 505, 455, 118);
          k.tone(c, ciPath(505, 455, 118), const Offset(505, 340), const Offset(505, 470), strength: 0.6);
          c.restore();
          ci(c, Paint()..color = const Color(0xFFFFFFFF), 548, 418, 22);
        },
      ),
      LessonStep(
        'Lo spessore delle palpebre',
        'La palpebra superiore ha uno spessore e fa ombra sull\'occhio; sopra c\'è la piega. Sotto, una linea leggera indica il bordo inferiore.',
        (c, k) {
          curve(c, k.l, [260, 470, 380, 340, 560, 310, 760, 450]);
          curve(c, k.t, [270, 520, 420, 600, 600, 590, 750, 505]);
          k.tone(c, eyeShape(500, 490, 520, left: true), const Offset(500, 380), const Offset(500, 470), strength: 0.35);
        },
      ),
      LessonStep(
        'Ciglia',
        'Le ciglia nascono dal bordo della palpebra, curvano verso l\'esterno e verso l\'alto; più lunghe e fitte all\'angolo esterno. '
            'Quelle inferiori sono più corte e rade.',
        (c, k) {
          for (var i = 0; i <= 14; i++) {
            final t = i / 14;
            final x = 290 + t * 470;
            final y = 470 - math.sin(t * math.pi) * 125 + t * 30;
            final len = 30 + t * 50;
            k.taper(c, [x, y, x + 10 + t * 18, y - len * 0.6, x + 26 + t * 38, y - len], 6);
          }
          for (var i = 0; i <= 8; i++) {
            final t = i / 8;
            final x = 400 + t * 330;
            final y = 590 - math.sin(t * math.pi) * 18 - t * 80;
            k.taper(c, [x, y, x + 6, y + 14, x + 14, y + 26], 4);
          }
        },
      ),
      LessonStep(
        'Il sopracciglio',
        'Il sopracciglio segue l\'arcata: più spesso sopra l\'angolo interno, sale fino a due terzi e scende assottigliandosi. '
            'Si disegna con tanti peli corti nella direzione di crescita, non con un contorno.',
        (c, k) {
          for (var i = 0; i < 34; i++) {
            final t = i / 33;
            final x = 230 + t * 580;
            final y = 280 - math.sin(t * math.pi * 0.85) * 85 + t * 30;
            final up = t < 0.25 ? -0.9 : 0.3;
            k.taper(c, [x, y + 18, x + 22, y + 4 + up * 10, x + 46, y - 2], 7);
          }
        },
      ),
      LessonStep.tavola(
        'La tavola di Bargue',
        'La tavola di Bargue mostra l\'occhio in molte posizioni, costruito con linee dritte: palpebra superiore spessa, iride tagliata, angoli diversi. Copiare un occhio per volta, prima lo schema poi le ombre.',
        'occhi',
      ),
    ],
  ),
  Lesson(
    id: 'naso',
    area: 'Ritratto',
    title: 'Il naso',
    subtitle: 'Volumi, narici e ombre',
    level: 'Base',
    minutes: 25,
    intro: 'Il naso si costruisce con volumi semplici: un cuneo per il dorso, una sfera per la punta e due più piccole per le ali. '
        'Più che con le linee, il naso si disegna con le ombre.',
    goals: ['Costruire il naso con volumi.', 'Disegnare narici e ali senza contornare tutto.', 'Dare forma con il chiaroscuro.'],
    mistakes: ['Contornare tutto il naso.', 'Narici come due puntini neri.', 'Dimenticare l\'ombra sotto la punta.'],
    exercises: ['Disegnare il naso di fronte, di tre quarti e di profilo.', 'Copiare cinque nasi diversi da fotografie.'],
    plate: 'nasi',
    practicePlate: 'nasi',
    steps: [
      LessonStep('Il cuneo del dorso', 'Due linee leggere scendono dalla radice e si allargano verso il basso, come un cuneo.', (c, k) {
        dash(c, k.g, 460, 170, 410, 620);
        dash(c, k.g, 540, 170, 590, 620);
      }, guide: true),
      LessonStep('Punta e ali', 'Un cerchio per la punta, due più piccoli ai lati e un po\' più in basso per le ali.', (c, k) {
        ci(c, k.g, 500, 640, 72);
        ci(c, k.g, 395, 675, 50);
        ci(c, k.g, 605, 675, 50);
      }, guide: true),
      LessonStep('Narici e contorno', 'Sotto la punta, due narici a virgola rivolte verso il centro; il contorno solo dove la forma gira.', (c, k) {
        c.drawPath(curvePath([432, 705, 456, 690, 480, 708, 460, 724, 432, 716], close: true), k.solid);
        c.drawPath(curvePath([568, 705, 544, 690, 520, 708, 540, 724, 568, 716], close: true), k.solid);
        curve(c, k.b, [350, 700, 345, 650, 380, 625, 430, 640]);
        curve(c, k.b, [650, 700, 655, 650, 620, 625, 570, 640]);
        curve(c, k.l, [440, 690, 500, 718, 560, 690]);
        curve(c, k.t, [540, 200, 548, 380, 566, 560, 572, 620]);
        curve(c, k.t, [462, 200, 456, 300, 448, 420]);
      }),
      LessonStep('Le ombre', 'Con la luce da sinistra: ombra sul lato destro del dorso, sotto la punta e intorno alle ali. La punta resta chiara.', (c, k) {
        k.tone(c, polyPath([540, 200, 600, 620, 560, 620, 520, 200], close: true), const Offset(600, 400), const Offset(520, 400), strength: 0.55);
        k.hatch(c, curvePath([430, 712, 500, 735, 570, 712, 560, 750, 440, 750], close: true), gap: 8, strength: 0.6);
        k.tone(c, ciPath(612, 676, 52), const Offset(660, 690), const Offset(590, 660), strength: 0.5);
      }),
      LessonStep.tavola(
        'La tavola di Bargue',
        'Nasi visti in molte angolazioni, costruiti con segmenti: le narici e l\'ombra sotto la punta sono le parti più scure.',
        'nasi',
      ),
    ],
  ),
  Lesson(
    id: 'bocca',
    area: 'Ritratto',
    title: 'La bocca',
    subtitle: 'Labbra, arco di Cupido e volume',
    level: 'Base',
    minutes: 25,
    intro: 'Le labbra poggiano sulla curva dei denti: la linea centrale è leggermente arcuata. '
        'Il labbro superiore di solito è più sottile e in ombra, quello inferiore più pieno e illuminato.',
    goals: ['Disegnare la linea centrale e l\'arco di Cupido.', 'Rendere il volume delle labbra con le ombre.'],
    mistakes: ['Contorno esterno scuro come la linea centrale.', 'Labbra simmetriche e rigide come un timbro.'],
    exercises: ['Disegnare una bocca sorridente, una seria e una aperta.', 'Disegnare la bocca di tre quarti.'],
    plate: 'bocche',
    practicePlate: 'bocche',
    steps: [
      LessonStep('Asse e linea centrale', 'Un asse verticale per la simmetria e la linea tra le labbra, con un piccolo avvallamento al centro.', (c, k) {
        dash(c, k.g, 500, 330, 500, 720);
        curve(c, k.b, [280, 520, 380, 510, 460, 515, 500, 528, 540, 515, 620, 510, 720, 520]);
      }),
      LessonStep('Il labbro superiore', 'Dagli angoli salire verso il centro formando le due punte dell\'arco di Cupido.', (c, k) {
        curve(c, k.l, [285, 518, 380, 470, 440, 448, 470, 458, 500, 470, 530, 458, 560, 448, 620, 470, 715, 518]);
      }),
      LessonStep('Il labbro inferiore', 'Una curva più ampia e piena, che parte poco dentro gli angoli e scende al centro.', (c, k) {
        curve(c, k.l, [310, 528, 400, 615, 500, 640, 600, 615, 690, 528]);
      }),
      LessonStep('Volume e ombre', 'Ombreggiare il labbro superiore, lasciare un riflesso sul labbro inferiore, scurire gli angoli e l\'ombra sotto il labbro.', (c, k) {
        k.hatch(c, curvePath([285, 518, 380, 470, 440, 448, 470, 458, 500, 470, 530, 458, 560, 448, 620, 470, 715, 518, 500, 528], close: true), gap: 8, strength: 0.6);
        k.tone(c, curvePath([310, 528, 400, 615, 500, 640, 600, 615, 690, 528, 500, 532], close: true), const Offset(500, 640), const Offset(500, 560), strength: 0.45);
        k.tone(c, ovPath(500, 680, 170, 40), const Offset(500, 668), const Offset(500, 700), strength: 0.35);
        ln(c, k.t, 470, 360, 466, 450);
        ln(c, k.t, 530, 360, 534, 450);
      }),
      LessonStep.tavola(
        'La tavola di Bargue',
        'Labbra di profilo e di tre quarti, costruite con segmenti: la linea centrale è sempre la più scura e decisa.',
        'bocche',
      ),
    ],
  ),
  Lesson(
    id: 'orecchio',
    area: 'Ritratto',
    title: 'L\'orecchio',
    subtitle: 'Elice, antelice e lobo',
    level: 'Intermedio',
    minutes: 25,
    intro: 'L\'orecchio sembra complicato, ma è fatto di poche forme: il bordo esterno (elice), una seconda curva interna a Y (antelice), '
        'la conca con il trago davanti e il lobo morbido in basso.',
    goals: ['Riconoscere le parti dell\'orecchio.', 'Disegnarle con le giuste sovrapposizioni.'],
    mistakes: ['Orecchio piatto senza l\'ombra della conca.', 'Lobo appuntito: è morbido e arrotondato.'],
    exercises: ['Disegnare l\'orecchio di fronte e di dietro.', 'Disegnare tre orecchie di persone diverse.'],
    plate: 'orecchie',
    practicePlate: 'orecchie',
    steps: [
      LessonStep('La forma a C', 'Disegnare una grande C con la parte alta più larga, come un punto interrogativo.', (c, k) {
        curve(c, k.g, [500, 180, 640, 200, 690, 330, 670, 480, 610, 600, 560, 720, 500, 790]);
      }, guide: true),
      LessonStep('L\'elice', 'Il bordo esterno ha spessore: si disegnano due linee parallele che seguono la C e rientrano verso la conca.', (c, k) {
        curve(c, k.b, [430, 300, 470, 190, 600, 175, 690, 270, 690, 420, 640, 560, 600, 660, 560, 760, 500, 800, 460, 760]);
        curve(c, k.l, [460, 300, 500, 220, 600, 215, 650, 290, 650, 420, 610, 540]);
      }),
      LessonStep('Antelice e conca', 'All\'interno, una forma a Y: due rami in alto che si uniscono e scendono. Sotto c\'è la cavità della conca.', (c, k) {
        curve(c, k.l, [500, 300, 560, 330, 600, 420, 580, 540, 520, 600]);
        curve(c, k.l, [560, 300, 600, 290, 610, 330]);
        curve(c, k.l, [470, 480, 500, 440, 540, 470, 545, 560, 500, 600]);
      }),
      LessonStep('Trago e lobo', 'Davanti alla conca un piccolo lembo (trago); in basso il lobo, morbido.', (c, k) {
        curve(c, k.l, [440, 470, 425, 520, 450, 570]);
        curve(c, k.l, [520, 640, 560, 700, 540, 770]);
      }),
      LessonStep('Le ombre', 'La conca è la zona più scura; ombre leggere sotto l\'elice e dietro l\'antelice.', (c, k) {
        k.hatch(c, curvePath([470, 480, 500, 440, 540, 470, 545, 560, 500, 600, 455, 560], close: true), gap: 7, cross: true, strength: 0.7);
        k.tone(c, curvePath([460, 300, 500, 220, 600, 215, 650, 290, 650, 420, 610, 540, 600, 420, 560, 330, 500, 300], close: true),
            const Offset(560, 240), const Offset(560, 360), strength: 0.45);
      }),
      LessonStep.tavola(
        'La tavola di Bargue',
        'Orecchie costruite prima con un poligono e poi con le ombre: la conca è la zona più scura, l\'elice ha sempre spessore.',
        'orecchie',
      ),
    ],
  ),
  Lesson(
    id: 'capelli',
    area: 'Ritratto',
    title: 'I capelli',
    subtitle: 'Masse, ciocche e luce',
    level: 'Intermedio',
    minutes: 30,
    intro: 'I capelli non si disegnano uno per uno: si pensano come masse e ciocche che hanno un volume, una direzione e una zona di luce. '
        'Solo alla fine si aggiungono pochi capelli isolati.',
    goals: ['Disegnare la massa dei capelli sopra il cranio.', 'Dividere la massa in ciocche.', 'Lasciare la fascia di luce.'],
    mistakes: ['Capelli schiacciati sul cranio: hanno spessore.', 'Migliaia di linee tutte uguali.', 'Nessuna zona di luce.'],
    exercises: ['Disegnare capelli lisci, mossi e ricci.', 'Disegnare una treccia partendo da una catena di ovali.'],
    plate: 'acconciatura',
    practicePlate: 'acconciatura',
    steps: [
      LessonStep('Cranio e massa', 'Disegnare la testa, poi la massa dei capelli che si stacca dal cranio di qualche millimetro.', (c, k) {
        ci(c, k.g, 500, 400, 210);
        curve(c, k.l, [270, 560, 250, 330, 360, 170, 520, 150, 680, 190, 760, 330, 740, 560, 760, 760, 700, 840]);
        curve(c, k.l, [270, 560, 250, 700, 300, 830]);
        curve(c, k.l, [330, 420, 330, 590, 410, 700, 500, 730, 590, 700, 670, 590, 670, 420]);
        curve(c, k.l, [500, 730, 495, 800, 470, 900]);
      }),
      LessonStep('La riga e la direzione', 'Segnare la riga e alcune linee che indicano la direzione in cui cadono le ciocche.', (c, k) {
        curve(c, k.g, [560, 160, 540, 230, 520, 290]);
        for (var i = 0; i < 6; i++) {
          curve(c, k.g, [530.0 - i * 12, 290.0, 440.0 - i * 40, 360.0 + i * 20, 330.0 - i * 10, 520.0 + i * 50]);
          curve(c, k.g, [540.0 + i * 10, 290.0, 640.0 + i * 25, 360.0 + i * 20, 720.0 + i * 4, 520.0 + i * 50]);
        }
      }, guide: true),
      LessonStep('Le ciocche', 'Disegnare le ciocche come nastri affusolati che seguono le direzioni, sovrapponendosi.', (c, k) {
        for (var i = 0; i < 7; i++) {
          k.taper(c, [530.0 - i * 10, 280.0, 430.0 - i * 38, 360.0 + i * 22, 320.0 - i * 8, 540.0 + i * 45, 300.0 - i * 4, 700.0 + i * 20], 9);
          k.taper(c, [545.0 + i * 8, 280.0, 640.0 + i * 22, 360.0 + i * 22, 720.0 + i * 4, 540.0 + i * 45, 740.0, 700.0 + i * 20], 9);
        }
      }),
      LessonStep('Luce e ombra', 'Lasciare una fascia chiara dove la luce colpisce la curva della testa; scurire la parte sotto e vicino al viso.', (c, k) {
        final mass = curvePath([270, 560, 250, 330, 360, 170, 520, 150, 680, 190, 760, 330, 740, 560, 760, 760, 700, 840, 520, 700, 300, 830], close: true);
        k.tone(c, mass, const Offset(500, 800), const Offset(500, 420), strength: 0.55);
        for (var i = 0; i < 9; i++) {
          k.taper(c, [300.0 + i * 50, 520.0 + (i % 3) * 20, 310.0 + i * 50, 640.0, 300.0 + i * 52, 780.0], 5);
        }
      }),
      LessonStep('Capelli isolati', 'Pochi capelli sottili che escono dalla massa rendono il disegno naturale.', (c, k) {
        for (var i = 0; i < 6; i++) {
          k.taper(c, [400.0 + i * 50, 180.0 - (i % 2) * 10, 420.0 + i * 52, 140.0 - (i % 3) * 8, 450.0 + i * 50, 120.0], 3);
        }
      }),
      LessonStep.tavola(
        'Capelli in un disegno finito',
        'Capelli raccolti in ciocche lucide: ogni ciocca è un piccolo cilindro con luce, mezzo tono e ombra, e i riflessi restano chiari. Le masse si disegnano prima dei singoli capelli.',
        'acconciatura',
      ),
    ],
  ),
  Lesson(
    id: 'espressioni',
    area: 'Ritratto',
    title: 'Le espressioni',
    subtitle: 'Gioia, tristezza, sorpresa, rabbia',
    level: 'Intermedio',
    minutes: 30,
    intro: 'Le espressioni cambiano soprattutto tre elementi: sopracciglia, occhi e bocca. '
        'Studiandole su un volto semplice si capisce come ogni muscolo modifica il viso.',
    goals: ['Capire come si muovono sopracciglia, palpebre e bocca.', 'Disegnare quattro espressioni di base.'],
    mistakes: ['Cambiare solo la bocca: un sorriso vero chiude anche gli occhi.', 'Esagerare tutto: spesso basta poco.'],
    exercises: ['Disegnare le quattro espressioni sulla stessa testa.', 'Inventare un\'espressione mista (sorpresa felice, rabbia trattenuta).'],
    plate: 'sorriso',
    practicePlate: 'sorriso',
    steps: [
      LessonStep('Gioia', 'Le guance salgono, gli occhi si socchiudono a mezzaluna, gli angoli della bocca vanno verso l\'alto.', (c, k) => _face(c, k, 270, 270, 0.4, mood: 1)),
      LessonStep('Tristezza', 'Gli angoli interni delle sopracciglia salgono, la bocca scende ai lati.', (c, k) => _face(c, k, 730, 270, 0.4, mood: 2)),
      LessonStep('Sorpresa', 'Sopracciglia alte e arcuate, occhi spalancati, bocca aperta a O.', (c, k) => _face(c, k, 270, 730, 0.4, mood: 3)),
      LessonStep('Rabbia', 'Sopracciglia basse e unite verso il centro, bocca serrata e tesa.', (c, k) => _face(c, k, 730, 730, 0.4, mood: 4)),
      LessonStep.tavola(
        'Un sorriso vero',
        'Nel sorriso autentico le guance salgono, gli occhi si socchiudono e si formano piccole pieghe agli angoli; la testa spesso si inclina.',
        'sorriso',
      ),
    ],
  ),
  Lesson(
    id: 'corpo',
    area: 'Ritratto',
    title: 'Il corpo umano',
    subtitle: 'Le proporzioni a 8 teste',
    level: 'Intermedio',
    minutes: 45,
    intro: 'Nella figura adulta idealizzata l\'altezza è circa otto volte la testa. '
        'Si usa questa misura per collocare spalle, vita, fianchi, ginocchia e piedi, poi si costruiscono i volumi.',
    goals: ['Usare la testa come unità.', 'Costruire il manichino con le articolazioni.', 'Rivestirlo con i volumi dei muscoli.'],
    tips: ['Le braccia distese arrivano a metà coscia.', 'Il gomito è all\'altezza della vita, il polso all\'altezza del pube.'],
    mistakes: ['Testa troppo grande: la figura sembra un bambino.', 'Gambe corte: sono metà dell\'altezza totale.'],
    exercises: ['Disegnare la figura di un bambino (5 teste) e di un adulto (8 teste) a confronto.', 'Disegnare il manichino in tre pose diverse.'],
    plate: 'statua',
    practicePlate: 'statua',
    steps: [
      LessonStep('Le otto misure', 'Tracciare un asse verticale e dividerlo in otto parti uguali: ognuna è alta quanto la testa.', (c, k) {
        ln(c, k.g, 500, 50, 500, 950);
        for (var i = 0; i <= 8; i++) {
          ln(c, k.g, 470, 50 + i * 112.5, 530, 50 + i * 112.5);
        }
      }, guide: true),
      LessonStep('Testa, spalle e bacino', 'Spalle larghe quasi due teste a un terzo della seconda misura; bacino alla fine della quarta.', (c, k) {
        ov(c, k.l, 500, 106, 82, 112);
        ln(c, k.l, 485, 162, 485, 195);
        ln(c, k.l, 515, 162, 515, 195);
        ln(c, k.l, 390, 205, 610, 205);
        ln(c, k.l, 420, 480, 580, 480);
      }),
      LessonStep('Busto e bacino', 'Il torace è un ovale, il bacino un cuneo; la vita, più stretta, li unisce.', (c, k) {
        ov(c, k.l, 500, 280, 190, 190);
        poly(c, k.l, [420, 440, 580, 440, 590, 500, 500, 545, 410, 500], close: true);
      }),
      LessonStep('Il manichino', 'Braccia e gambe come linee con cerchi alle articolazioni: gomiti alla vita, polsi al pube, ginocchia alla sesta misura.', (c, k) {
        for (final s in [-1.0, 1.0]) {
          ci(c, k.l, 500 + s * 110, 210, 15);
          poly(c, k.l, [500 + s * 110, 210, 500 + s * 132, 385, 500 + s * 140, 525]);
          ci(c, k.l, 500 + s * 132, 385, 12);
          ov(c, k.l, 500 + s * 143, 570, 34, 76);
          poly(c, k.l, [500 + s * 45, 505, 500 + s * 50, 725, 500 + s * 45, 915]);
          ci(c, k.l, 500 + s * 50, 725, 14);
          poly(c, k.l, [500 + s * 45, 915, 500 + s * 80, 945, 500 + s * 30, 945]);
        }
      }),
      LessonStep('I volumi', 'Rivestire lo schema: collo, deltoidi, braccia che si assottigliano ai polsi, cosce e polpacci.', (c, k) {
        curve(c, k.b, [470, 165, 465, 195, 400, 210, 380, 260, 372, 330, 360, 400, 348, 480, 345, 530]);
        curve(c, k.b, [530, 165, 535, 195, 600, 210, 620, 260, 628, 330, 640, 400, 652, 480, 655, 530]);
        curve(c, k.b, [415, 260, 425, 360, 430, 420, 415, 480, 420, 560, 428, 650, 438, 725, 432, 800, 440, 910]);
        curve(c, k.b, [585, 260, 575, 360, 570, 420, 585, 480, 580, 560, 572, 650, 562, 725, 568, 800, 560, 910]);
        curve(c, k.b, [490, 545, 495, 640, 478, 725, 470, 820, 470, 910]);
        curve(c, k.b, [510, 545, 505, 640, 522, 725, 530, 820, 530, 910]);
      }),
      LessonStep('Chiaroscuro', 'Ombreggiare il lato del corpo lontano dalla luce per dare volume.', (c, k) {
        k.tone(c, polyPath([540, 210, 620, 230, 655, 530, 585, 520, 572, 650, 562, 725, 560, 910, 520, 910, 520, 540], close: true),
            const Offset(640, 500), const Offset(520, 500), strength: 0.45);
      }),
      LessonStep.tavola(
        'Una statua antica: le proporzioni',
        'Una figura intera classica: misurare quante teste è alta, dove cadono capezzoli, ombelico, inguine, ginocchia. Il peso poggia su una gamba e il bacino si inclina.',
        'statua',
      ),
      LessonStep.tavola(
        'Il torso',
        'Il torso del Belvedere: i muscoli sono grandi piani di luce e ombra, non linee. Si cercano prima le masse (torace, addome, fianco), poi i dettagli.',
        'torso',
      ),
      LessonStep.tavola(
        'Il braccio: lo schema',
        'Il braccio disteso costruito con pochi segmenti: spalla, gomito e polso cambiano la direzione del contorno.',
        'braccio_schema',
      ),
      LessonStep.tavola(
        'Il braccio piegato',
        'Un braccio muscoloso in tensione: deltoide, bicipite e muscoli dell\'avambraccio si leggono attraverso il chiaroscuro.',
        'braccio',
      ),
      LessonStep.tavola(
        'La gamba',
        'Lo schema e il modellato della gamba: il ginocchio come snodo, il polpaccio che sporge dietro, la caviglia sottile.',
        'gamba',
      ),
    ],
  ),
  Lesson(
    id: 'movimento',
    area: 'Ritratto',
    title: 'La figura in movimento',
    subtitle: 'Linea d\'azione e gesto',
    level: 'Avanzato',
    minutes: 40,
    intro: 'Per disegnare una figura viva si parte dal gesto, non dai dettagli: una sola linea curva, la linea d\'azione, '
        'racconta il movimento di tutto il corpo. Il resto si appoggia su di essa.',
    goals: ['Trovare la linea d\'azione.', 'Inclinare spalle e bacino in modo opposto (contrapposto).', 'Costruire la posa con il manichino.'],
    mistakes: ['Figura rigida e simmetrica.', 'Partire dal contorno invece che dal gesto.', 'Peso del corpo non sostenuto da un piede.'],
    exercises: ['Disegnare venti gesti da 30 secondi ciascuno da foto di sportivi.', 'Disegnare la stessa persona che cammina, corre e salta.'],
    plate: 'posa_china',
    practicePlate: 'posa_china',
    steps: [
      LessonStep('La linea d\'azione', 'Una curva unica dalla testa al piede d\'appoggio: è il movimento della figura.', (c, k) {
        curve(c, k.b, [430, 80, 500, 300, 560, 520, 520, 720, 460, 930]);
      }),
      LessonStep('Spalle e bacino', 'Spalle e bacino si inclinano in direzioni opposte: il bacino scende dalla parte della gamba libera.', (c, k) {
        ov(c, k.l, 440, 120, 80, 104);
        ln(c, k.l, 360, 230, 580, 200);
        ln(c, k.l, 450, 500, 620, 540);
      }),
      LessonStep('Il manichino', 'Braccia e gambe con le articolazioni; una gamba sostiene il peso, l\'altra è rilassata o in avanti.', (c, k) {
        poly(c, k.l, [360, 230, 300, 380, 360, 500]);
        poly(c, k.l, [580, 200, 680, 300, 760, 220]);
        poly(c, k.l, [470, 505, 500, 720, 460, 930]);
        poly(c, k.l, [600, 535, 700, 700, 760, 880]);
        for (final p in const [[300.0, 380.0], [680.0, 300.0], [500.0, 720.0], [700.0, 700.0]]) {
          ci(c, k.l, p[0], p[1], 14);
        }
      }),
      LessonStep('Torace e bacino in volume', 'Due volumi che ruotano uno rispetto all\'altro: torace e bacino seguono l\'inclinazione di spalle e fianchi.', (c, k) {
        c.save();
        c.translate(480, 320);
        c.rotate(-0.12);
        ov(c, k.l, 0, 0, 200, 210);
        c.restore();
        c.save();
        c.translate(535, 520);
        c.rotate(0.22);
        ov(c, k.l, 0, 0, 180, 110);
        c.restore();
      }),
      LessonStep('Il contorno', 'Rivestire con contorni morbidi che seguono il gesto, accentuando i muscoli tesi.', (c, k) {
        curve(c, k.b, [400, 200, 340, 260, 300, 380, 340, 480, 370, 510]);
        curve(c, k.b, [570, 190, 650, 260, 690, 300, 760, 210]);
        curve(c, k.b, [440, 520, 470, 640, 470, 760, 450, 930]);
        curve(c, k.b, [610, 560, 690, 680, 730, 800, 770, 880]);
        curve(c, k.b, [400, 200, 410, 330, 440, 520]);
        curve(c, k.b, [575, 210, 590, 330, 610, 560]);
      }),
      LessonStep.tavola(
        'Una statua in azione',
        'La figura si china ad allacciare il sandalo: la linea d\'azione parte dalla testa, passa per la schiena curva e scende alla gamba d\'appoggio.',
        'statua_azione',
      ),
      LessonStep.tavola(
        'Figura dal vero: chinarsi',
        'Dalla terza parte del corso di Bargue, le figure dal modello vivente: solo il contorno, ma ogni linea segue il gesto e il peso.',
        'posa_china',
      ),
      LessonStep.tavola(
        'Figura dal vero: appoggiarsi',
        'Il peso è su una gamba e su un braccio appoggiato: spalle e bacino si inclinano in direzioni opposte.',
        'posa_appoggio',
      ),
      LessonStep.tavola(
        'Figura dal vero: le braccia aperte',
        'Gesto ampio, quasi danzato: le braccia allargano la figura, la gamba piegata dà movimento.',
        'posa_braccia',
      ),
    ],
  ),
  Lesson(
    id: 'mani',
    area: 'Ritratto',
    title: 'Le mani',
    subtitle: 'Palmo, dita, pollice e pieghe',
    level: 'Avanzato',
    minutes: 45,
    intro: 'La mano si semplifica in un palmo quasi quadrato e cinque dita fatte di segmenti. '
        'Il dito medio è lungo circa quanto il palmo; le nocche formano un arco.',
    goals: ['Costruire la mano con palmo e segmenti.', 'Disegnare le dita come cilindri.', 'Aggiungere pieghe, unghie e ombre.'],
    tips: ['Usare la propria mano come modello davanti a sé.', 'Ogni dito ha tre falangi (il pollice due) che si accorciano verso la punta.'],
    mistakes: ['Dita tutte lunghe uguali.', 'Pollice attaccato in alto: parte dal polso.', 'Dita piatte come bastoncini.'],
    exercises: ['Disegnare la propria mano aperta, chiusa a pugno e mentre impugna una matita.', 'Disegnare solo le dita come cilindri in dieci posizioni.'],
    plate: 'mano_indica',
    practicePlate: 'mani_profilo',
    steps: [
      LessonStep('Il palmo', 'Un quadrato con gli angoli arrotondati, un po\' più stretto verso il polso.', (c, k) {
        c.drawRRect(RRect.fromLTRBR(370, 520, 630, 780, const Radius.circular(40)), k.g);
        ln(c, k.g, 410, 780, 420, 880);
        ln(c, k.g, 590, 780, 580, 880);
      }, guide: true),
      LessonStep('L\'arco delle dita', 'Le punte formano un arco: medio più lungo, anulare e indice quasi uguali, mignolo più corto.', (c, k) {
        curve(c, k.g, [380, 360, 450, 270, 520, 255, 590, 290, 625, 370]);
        ln(c, k.g, 400, 525, 388, 345);
        ln(c, k.g, 463, 515, 452, 275);
        ln(c, k.g, 527, 515, 527, 258);
        ln(c, k.g, 590, 525, 605, 300);
      }, guide: true),
      LessonStep('Le dita come cilindri', 'Rivestire ogni linea con due contorni, un po\' più larghi alle articolazioni, e arrotondare le punte.', (c, k) {
        void finger(double x0, double y0, double x1, double y1, double w) {
          final d = Offset(x1 - x0, y1 - y0);
          final l = d.distance;
          final n = Offset(-d.dy / l, d.dx / l);
          final u = d / l;
          final pts = <double>[];
          for (final t in [0.0, 0.4, 0.72, 0.95]) {
            final p = Offset(x0, y0) + d * t + n * (w * (t == 0.4 || t == 0.72 ? 1.08 : 1));
            pts.addAll([p.dx, p.dy]);
          }
          curve(c, k.b, pts);
          final pts2 = <double>[];
          for (final t in [0.0, 0.4, 0.72, 0.95]) {
            final p = Offset(x0, y0) + d * t - n * (w * (t == 0.4 || t == 0.72 ? 1.08 : 1));
            pts2.addAll([p.dx, p.dy]);
          }
          curve(c, k.b, pts2);
          final tip = Offset(x1, y1) - u * (w * 0.2);
          c.drawArc(Rect.fromCircle(center: tip, radius: w), math.atan2(n.dy, n.dx), math.pi, false, k.b);
        }

        finger(400, 525, 388, 345, 22);
        finger(463, 515, 452, 275, 24);
        finger(527, 515, 527, 258, 24);
        finger(590, 525, 605, 300, 21);
      }),
      LessonStep('Il pollice', 'Parte dal lato del palmo vicino al polso, con un grosso muscolo alla base e due falangi.', (c, k) {
        curve(c, k.b, [385, 760, 320, 690, 285, 600, 262, 510, 275, 485, 300, 500, 330, 590, 380, 640]);
        curve(c, k.t, [300, 560, 322, 548]);
        curve(c, k.b, [612, 528, 628, 640, 622, 760, 595, 880]);
        curve(c, k.b, [385, 760, 400, 820, 420, 880]);
        curve(c, k.t, [378, 530, 368, 600, 372, 660]);
      }),
      LessonStep('Pieghe e unghie', 'Piccole linee curve alle articolazioni, le unghie sulle punte e le linee del palmo vicino alla base delle dita.', (c, k) {
        for (final f in const [[400.0, 525.0, 388.0, 345.0], [463.0, 515.0, 452.0, 275.0], [527.0, 515.0, 527.0, 258.0], [590.0, 525.0, 605.0, 300.0]]) {
          for (final t in [0.4, 0.72]) {
            final x = f[0] + (f[2] - f[0]) * t, y = f[1] + (f[3] - f[1]) * t;
            curve(c, k.t, [x - 14, y - 2, x, y + 3, x + 14, y - 2]);
          }
          final nx = f[0] + (f[2] - f[0]) * 0.9, ny = f[1] + (f[3] - f[1]) * 0.9;
          ov(c, k.t, nx, ny, 24, 32);
        }
        curve(c, k.t, [380, 560, 470, 545, 560, 560, 625, 545]);
      }),
      LessonStep('Le ombre', 'Ombra tra le dita e sul lato del palmo opposto alla luce.', (c, k) {
        k.tone(c, polyPath([630, 520, 630, 780, 560, 780, 590, 520], close: true), const Offset(630, 650), const Offset(560, 650), strength: 0.5);
        for (final x in [430.0, 495.0, 558.0]) {
          k.hatch(c, polyPath([x - 8, 520, x + 8, 520, x + 6, 400, x - 6, 400], close: true), gap: 6, strength: 0.6);
        }
      }),
      LessonStep.tavola(
        'Le tavole di Bargue: la mano di profilo',
        'Ogni mano si costruisce prima dentro un parallelepipedo, poi con un poligono che segue nocche e dita, infine con le ombre. Le dita sono trattate come blocchi, mai come linee sottili.',
        'mani_profilo',
      ),
      LessonStep.tavola(
        'La mano che impugna',
        'Lo schema a segmenti fissa la direzione di ogni dito attorno all\'oggetto; nel disegno finito l\'ombra tra le dita chiuse è la parte più scura.',
        'mano_impugna',
      ),
      LessonStep.tavola(
        'La mano che indica',
        'Dita distese e scorciate: la lunghezza apparente cambia con la rotazione. Misurare ogni falange rispetto al palmo.',
        'mano_indica',
      ),
      LessonStep.tavola(
        'La mano che sostiene',
        'Il palmo aperto in scorcio: le dita si sovrappongono e si accorciano. Prima la sagoma generale, poi le singole dita.',
        'mano_tiene',
      ),
    ],
  ),
  Lesson(
    id: 'piedi',
    area: 'Ritratto',
    title: 'I piedi',
    subtitle: 'Di profilo e di fronte',
    level: 'Intermedio',
    minutes: 30,
    intro: 'Visto di lato, il piede è un cuneo: alto alla caviglia, basso verso le dita. '
        'Il tallone è arrotondato e l\'arco plantare si solleva tra tallone e pianta.',
    goals: ['Costruire il piede con il cuneo.', 'Disegnare l\'arco plantare e le dita.'],
    tips: ['La caviglia interna è più alta di quella esterna.', 'Il piede è lungo circa quanto l\'avambraccio.'],
    mistakes: ['Pianta piatta senza arco.', 'Dita tutte della stessa lunghezza.'],
    exercises: ['Disegnare il proprio piede di lato e dall\'alto.', 'Disegnare una scarpa partendo dal cuneo.'],
    plate: 'piede_profilo',
    practicePlate: 'piede_profilo',
    steps: [
      LessonStep('Il cuneo', 'Un triangolo: caviglia, tallone e punta delle dita.', (c, k) {
        poly(c, k.g, [450, 330, 380, 650, 820, 670], close: true);
      }, guide: true),
      LessonStep('Tallone, pianta, caviglia', 'Tre cerchi: tallone, pianta sotto le dita, malleolo della caviglia.', (c, k) {
        ci(c, k.g, 420, 610, 55);
        ci(c, k.g, 700, 640, 40);
        ci(c, k.g, 455, 450, 28);
      }, guide: true),
      LessonStep('Il contorno', 'Dal collo del piede alle dita; sotto, la pianta tocca terra al tallone e sotto le dita, con l\'arco sollevato.', (c, k) {
        curve(c, k.b, [470, 200, 480, 330, 520, 450, 620, 540, 760, 600, 830, 640, 825, 670]);
        curve(c, k.b, [400, 200, 395, 400, 370, 560, 365, 640, 410, 668]);
        curve(c, k.b, [410, 668, 500, 660, 560, 645, 650, 670, 825, 672]);
        ci(c, k.t, 455, 450, 22);
      }),
      LessonStep('Dita e ombre', 'L\'alluce è il più grosso; le altre dita sono piccole curve. Ombreggiare l\'arco e il lato in ombra.', (c, k) {
        curve(c, k.l, [760, 600, 790, 610, 815, 630]);
        curve(c, k.l, [740, 615, 770, 625, 790, 650]);
        ov(c, k.t, 805, 625, 30, 16);
        k.tone(c, curvePath([500, 660, 560, 645, 650, 670, 560, 630], close: true), const Offset(560, 670), const Offset(560, 630), strength: 0.6);
        k.tone(c, curvePath([400, 200, 395, 400, 370, 560, 365, 640, 420, 600, 450, 400, 470, 200], close: true),
            const Offset(380, 400), const Offset(460, 400), strength: 0.4);
      }),
      LessonStep.tavola(
        'Le tavole di Bargue: il piede di profilo',
        'Il piede si inscrive in un triangolo (il cuneo), poi in un poligono che segna caviglia, collo del piede, tallone e dita; infine le ombre definiscono l\'arco plantare.',
        'piede_profilo',
      ),
      LessonStep.tavola(
        'Il tallone e la caviglia',
        'Viste da dietro e di tre quarti: il tendine d\'Achille, i due malleoli a altezze diverse e il tallone arrotondato. Notare come l\'ombra disegna il volume.',
        'piede_tallone',
      ),
    ],
  ),
  Lesson(
    id: 'ritratto_foto',
    area: 'Ritratto',
    title: 'Ritratto da foto',
    subtitle: 'Griglia, misure e valori per la somiglianza',
    level: 'Intermedio',
    minutes: 60,
    intro: 'Copiare un volto da una foto è il modo migliore per imparare la somiglianza, perché il modello sta fermo e si può misurare con calma. '
        'Il metodo è sempre lo stesso: forma generale, punti chiave, masse di ombra e solo alla fine i dettagli. '
        'Nell\'esercizio la foto si apre dal pulsante in alto nella barra della lezione, con griglia, vista a valori e possibilità di capovolgerla.',
    goals: [
      'Scegliere una foto adatta al ritratto.',
      'Riportare le proporzioni con la griglia e con le misure relative.',
      'Costruire la somiglianza con le masse di chiaro e scuro.',
    ],
    materials: 'Una foto nitida del volto (nell\'esercizio: «Foto modello»); matita HB, 2B e 4B, gomma pane, eventualmente sfumino.',
    tips: [
      'La somiglianza dipende più dalle distanze (occhi, naso, bocca, mento) che dalla perfezione dei singoli elementi.',
      'Socchiudere gli occhi guardando la foto: i dettagli spariscono e restano le masse di ombra.',
      'Copiare la foto capovolta obbliga a vedere forme e non «un occhio» o «un naso»: è un esercizio classico per disegnare ciò che si vede davvero.',
    ],
    mistakes: [
      'Partire da un occhio e finirlo prima di aver costruito la testa: tutto il resto non torna.',
      'Disegnare gli elementi «come si sa che sono» invece di come appaiono nella foto.',
      'Ombre troppo timide: senza un vero scuro la somiglianza si perde.',
      'Foto con il flash frontale: il volto appare piatto e senza ombre.',
    ],
    exercises: [
      'Copiare la stessa foto due volte: una con la griglia e una senza, poi confrontare.',
      'Copiare una foto capovolta senza mai girarla prima della fine.',
      'Disegnare un ritratto solo a masse (tre valori) in quindici minuti.',
    ],
    plate: 'ragazza',
    practicePlate: 'ragazza',
    steps: [
      LessonStep(
        'Scegliere la foto',
        'Serve una foto nitida, con il volto grande e una luce laterale che crei ombre chiare. '
            'Evitare il flash frontale, gli occhiali da sole e le pose troppo di scorcio per i primi ritratti.',
        (c, k) {
          c.drawRRect(RRect.fromLTRBR(50, 250, 330, 610, const Radius.circular(10)), k.b);
          if (!drawPlate(c, 'ragazza', box: const Rect.fromLTWH(50, 250, 280, 360))) {
            c.save();
            c.clipRRect(RRect.fromLTRBR(50, 250, 330, 610, const Radius.circular(10)));
            portraitAt(c, k, 190, 420, 0.36);
            c.restore();
          }
          ci(c, k.l, 90, 150, 26);
          for (var i = 0; i < 6; i++) {
            final a = i * math.pi / 3;
            c.drawLine(pol(90, 150, 36, a), pol(90, 150, 50, a), k.t);
          }
          dash(c, k.g, 130, 180, 230, 300);
          c.drawRect(const Rect.fromLTWH(420, 100, 520, 670), k.l);
        },
        tip: 'Nell\'esercizio, il pulsante con la foto nella barra della lezione apre la foto modello.',
      ),
      LessonStep(
        'La griglia',
        'Dividere la foto e il foglio nella stessa griglia (per esempio 4×4). Il foglio deve avere le stesse proporzioni della foto: '
            'si copia un quadrato alla volta, guardando dove le linee del volto tagliano i lati di ogni cella.',
        (c, k) {
          const small = Rect.fromLTWH(50, 250, 280, 360);
          const big = Rect.fromLTWH(420, 100, 520, 670);
          for (final r in [small, big]) {
            for (var i = 1; i < 4; i++) {
              ln(c, k.g, r.left + r.width * i / 4, r.top, r.left + r.width * i / 4, r.bottom);
              ln(c, k.g, r.left, r.top + r.height * i / 4, r.right, r.top + r.height * i / 4);
            }
          }
          dash(c, k.g, 340, 430, 405, 430);
          poly(c, k.g, [390, 415, 410, 430, 390, 445]);
        },
        guide: true,
        tip: 'Nell\'esercizio la griglia compare insieme sulla foto e sul foglio: si cambia con il pulsante a griglia.',
      ),
      LessonStep(
        'La forma a blocchi',
        'Con linee dritte e leggere tracciare la sagoma di testa, capelli, collo e spalle. Niente curve per ora: '
            'pochi segmenti che seguono gli angoli principali. Controllare la larghezza rispetto all\'altezza.',
        (c, k) {
          poly(c, k.l, [540, 250, 680, 170, 800, 210, 860, 330, 860, 470, 830, 560, 760, 650, 680, 690, 610, 650, 560, 560, 540, 450], close: true);
          poly(c, k.l, [520, 300, 600, 150, 760, 130, 880, 220, 900, 400, 870, 470]);
          poly(c, k.l, [620, 660, 600, 760, 440, 800]);
          poly(c, k.l, [760, 650, 780, 760, 940, 800]);
        },
      ),
      LessonStep(
        'I punti chiave',
        'Segnare con piccoli tratti la linea degli occhi, la base del naso, la bocca e il mento. '
            'Misurare con la matita: quanti «occhi» ci sono tra gli occhi? La bocca arriva sotto le pupille? '
            'Il triangolo occhi-bocca è la chiave della somiglianza.',
        (c, k) {
          dash(c, k.g, 530, 400, 880, 400);
          dash(c, k.g, 560, 510, 860, 510);
          dash(c, k.g, 580, 580, 840, 580);
          poly(c, k.l, [640, 400, 770, 400, 705, 580], close: true);
          for (final x in [640.0, 770.0]) {
            curve(c, k.l, [x - 40, 402, x, 385, x + 40, 402]);
            curve(c, k.t, [x - 36, 405, x, 414, x + 36, 405]);
          }
          curve(c, k.l, [680, 505, 705, 518, 730, 505]);
          curve(c, k.l, [655, 580, 705, 574, 755, 580]);
        },
        guide: true,
      ),
      LessonStep(
        'Le masse di ombra',
        'Guardare la foto nella vista a tre valori: ogni zona è chiara, media o scura. Riempire tutte le zone scure con un tono uniforme, '
            'senza dettagli: lato del volto in ombra, orbite, sotto il naso, sotto il labbro, sotto il mento e capelli.',
        (c, k) {
          final head = polyPath([540, 250, 680, 170, 800, 210, 860, 330, 860, 470, 830, 560, 760, 650, 680, 690, 610, 650, 560, 560, 540, 450], close: true);
          c.save();
          c.clipPath(head);
          k.hatch(c, curvePath([760, 200, 800, 350, 790, 500, 740, 640, 900, 700, 900, 200], close: true), gap: 8, cross: true, strength: 0.7);
          c.restore();
          for (final x in [640.0, 770.0]) {
            k.tone(c, ovPath(x, 395, 110, 60), Offset(x, 375), Offset(x, 410), strength: 0.5);
          }
          k.hatch(c, ovPath(715, 535, 70, 24), gap: 6, strength: 0.7);
          k.hatch(c, ovPath(705, 610, 80, 20), gap: 6, strength: 0.6);
          k.hatch(c, polyPath([610, 650, 680, 690, 760, 650, 780, 760, 600, 760], close: true), gap: 8, strength: 0.6);
          k.hatch(c, polyPath([520, 300, 600, 150, 760, 130, 880, 220, 900, 400, 870, 470, 860, 330, 800, 210, 680, 170, 540, 250], close: true), angle: -1.1, gap: 7, cross: true, strength: 0.75);
        },
        tip: 'Il pulsante «Vista» del riquadro modello passa da colori a grigi, tre valori e cinque valori.',
      ),
      LessonStep(
        'Mezzetoni e dettagli',
        'Sfumare il passaggio tra luce e ombra, poi definire occhi, narici e labbra solo dove la foto li mostra netti. '
            'Il punto più scuro (pupille, angolo della bocca) e il più chiaro (riflesso negli occhi) si mettono per ultimi.',
        (c, k) {
          final head = polyPath([540, 250, 680, 170, 800, 210, 860, 330, 860, 470, 830, 560, 760, 650, 680, 690, 610, 650, 560, 560, 540, 450], close: true);
          k.tone(c, head, const Offset(860, 420), const Offset(680, 420), strength: 0.45);
          for (final x in [640.0, 770.0]) {
            ci(c, k.solid, x, 400, 11);
            ci(c, Paint()..color = const Color(0xFFFFFFFF), x + 4, 396, 3.5);
          }
          k.taper(c, [600, 360, 640, 345, 682, 356], 10);
          k.taper(c, [728, 356, 770, 345, 810, 362], 10);
          curve(c, k.b, [655, 580, 690, 575, 705, 582, 720, 575, 755, 580]);
        },
      ),
      LessonStep(
        'Il controllo',
        'Allontanarsi dal disegno, guardarlo capovolto o allo specchio: gli errori di simmetria e di proporzione saltano all\'occhio. '
            'Correggere le distanze prima dei dettagli.',
        (c, k) {
          c.drawPath(Path()..addArc(Rect.fromCircle(center: const Offset(190, 790), radius: 80), -0.3, 4.6), k.l);
          poly(c, k.l, [254, 728, 264, 765, 226, 760]);
          c.save();
          c.translate(190, 790);
          c.rotate(math.pi);
          c.scale(0.28);
          c.translate(-700, -430);
          c.drawPath(polyPath([540, 250, 680, 170, 800, 210, 860, 330, 860, 470, 830, 560, 760, 650, 680, 690, 610, 650, 560, 560, 540, 450], close: true), k.t);
          c.restore();
        },
      ),
    ],
  ),
  Lesson(
    id: 'ritratto_vivo',
    area: 'Ritratto',
    title: 'Ritratto dal vivo',
    subtitle: 'Posa, misure a braccio teso e gesto',
    level: 'Avanzato',
    minutes: 90,
    intro: 'Dal vivo il modello si muove, la luce cambia e si vede in tre dimensioni: è più difficile della foto, ma insegna a vedere i volumi. '
        'Si lavora per sessioni brevi, misurando con la matita a braccio teso e fissando subito le cose importanti.',
    goals: [
      'Organizzare posa, luce e punto di vista.',
      'Misurare proporzioni e angoli con la matita a braccio teso.',
      'Costruire il ritratto per masse in tempi brevi.',
    ],
    materials: 'Matite HB, 2B, 4B (o carboncino), gomma pane, una lampada laterale; un modello disposto a stare fermo, oppure il proprio volto allo specchio.',
    tips: [
      'Stare sempre nella stessa posizione e tenere il braccio sempre ben teso: altrimenti le misure cambiano.',
      'Fare pause ogni 20 minuti: rimettere il modello nella stessa posa segnando a terra la posizione della sedia.',
      'L\'autoritratto allo specchio è il modello più paziente che esista.',
    ],
    mistakes: [
      'Muovere la testa mentre si misura.',
      'Inseguire i dettagli mentre la posa cambia: prima le masse, poi i particolari.',
      'Luce dall\'alto della stanza: il volto risulta piatto o con orbite tutte nere.',
    ],
    exercises: [
      'Autoritratto allo specchio in 30 minuti, solo a masse.',
      'Dieci schizzi di 3 minuti di persone che leggono o guardano la TV.',
      'Ritratto di un amico in tre sedute da 20 minuti.',
    ],
    plate: 'giovane',
    steps: [
      LessonStep(
        'Posa e luce',
        'Il modello siede comodo, un po\' ruotato (tre quarti), con una lampada laterale leggermente in alto. '
            'Chi disegna si mette a circa due metri, con il foglio verticale accanto al modello per guardare l\'uno e l\'altro senza muovere la testa.',
        (c, k) {
          portraitAt(c, k, 270, 380, 0.3);
          curve(c, k.l, [215, 470, 150, 500, 120, 620]);
          curve(c, k.l, [325, 470, 390, 500, 420, 620]);
          ln(c, k.l, 70, 840, 70, 300);
          poly(c, k.l, [30, 300, 110, 300, 95, 245, 45, 245], close: true);
          for (var i = 0; i < 3; i++) {
            dash(c, k.g, 115, 285.0 + i * 20, 190, 300.0 + i * 45);
          }
          ln(c, k.g, 20, 860, 980, 860);
          c.drawRect(const Rect.fromLTWH(460, 120, 500, 700), k.l);
        },
        tip: 'A destra il foglio: nei passi seguenti il ritratto si costruisce lì.',
      ),
      LessonStep(
        'Misurare a braccio teso',
        'Chiudere un occhio, tendere il braccio e allineare la punta della matita alla sommità della testa: con il pollice si segna il mento. '
            'L\'altezza della testa diventa l\'unità per confrontare larghezze e distanze (spalle, collo, occhi).',
        (c, k) {
          k.taper(c, [40, 940, 140, 780, 230, 640], 40);
          k.taper(c, [225, 650, 250, 610, 262, 590], 30);
          k.taper(c, [258, 260, 258, 600], 10, smooth: false);
          dash(c, k.g, 262, 290, 350, 290);
          dash(c, k.g, 262, 470, 350, 470);
          poly(c, k.l, [400, 290, 400, 470]);
          poly(c, k.l, [388, 302, 400, 290, 412, 302]);
          poly(c, k.l, [388, 458, 400, 470, 412, 458]);
        },
        tip: 'Non serve misurare in centimetri: si confrontano rapporti, ad esempio «le spalle sono larghe due teste».',
      ),
      LessonStep(
        'Angoli e allineamenti',
        'Tenere la matita orizzontale o verticale davanti al modello per leggere gli angoli: inclinazione degli occhi, della bocca, della mascella. '
            'Sul foglio si riportano come linee leggere; una verticale dall\'angolo dell\'occhio mostra cosa c\'è sotto (narice, angolo della bocca).',
        (c, k) => _onSheet(c, () {
          c.drawPath(_vivoHead(), k.l);
          dash(c, k.g, 330, 370, 840, 400);
          dash(c, k.g, 380, 560, 820, 520);
          dash(c, k.g, 560, 150, 560, 760);
          dash(c, k.g, 690, 150, 690, 760);
          for (final p in const [[560.0, 380.0], [690.0, 390.0], [560.0, 545.0], [690.0, 535.0]]) {
            ci(c, k.solid, p[0], p[1], 9);
          }
        }),
        guide: true,
      ),
      LessonStep(
        'Il gesto in pochi minuti',
        'In cinque minuti fissare inclinazione della testa, collo e spalle, e la massa dei capelli. È lo scheletro del ritratto: '
            'se il modello si muove, si torna a questo schema.',
        (c, k) => _onSheet(c, () {
          c.drawPath(_vivoHead(), k.b);
          curve(c, k.b, [480, 600, 470, 700, 420, 760, 220, 820]);
          curve(c, k.b, [690, 610, 700, 700, 760, 760, 920, 820]);
          final hair = _vivoHair();
          c.drawPath(hair, k.l);
          k.hatch(c, hair, angle: -1.0, gap: 9, strength: 0.6);
        }),
      ),
      LessonStep(
        'Masse di chiaroscuro',
        'Socchiudere gli occhi e stendere un tono unico su tutta la parte in ombra; poi le ombre più profonde: orbite, sotto il naso, sotto il mento.',
        (c, k) => _onSheet(c, () {
          c.save();
          c.clipPath(_vivoHead());
          k.hatch(c, curvePath([680, 180, 720, 330, 700, 470, 640, 650, 800, 650, 800, 180], close: true), gap: 8, cross: true, strength: 0.65);
          c.restore();
          for (final p in const [[560.0, 380.0], [690.0, 390.0]]) {
            k.tone(c, ovPath(p[0], p[1], 100, 56), Offset(p[0], p[1] - 20), Offset(p[0], p[1] + 20), strength: 0.5);
          }
          k.hatch(c, ovPath(630, 490, 70, 22), gap: 6, strength: 0.7);
          k.hatch(c, polyPath([520, 630, 640, 645, 700, 610, 700, 720, 500, 720], close: true), gap: 8, strength: 0.55);
        }),
      ),
      LessonStep(
        'Il punto focale',
        'Rifinire solo la zona più importante, di solito gli occhi: pupille, palpebre, sopracciglia. Il resto può restare più libero: '
            'un ritratto dal vivo vive anche dei segni lasciati aperti.',
        (c, k) => _onSheet(c, () {
          for (final p in const [[560.0, 385.0], [690.0, 392.0]]) {
            c.drawPath(eyeShape(p[0], p[1], 84), k.l);
            ci(c, k.solid, p[0] + 4, p[1] - 2, 13);
            ci(c, Paint()..color = const Color(0xFFFFFFFF), p[0] + 8, p[1] - 6, 4);
            k.taper(c, [p[0] - 48, p[1] - 40, p[0], p[1] - 58, p[0] + 48, p[1] - 42], 11);
          }
          curve(c, k.l, [610, 470, 630, 500, 660, 492]);
          curve(c, k.b, [580, 560, 630, 555, 690, 548]);
        }),
      ),
      LessonStep.tavola(
        'Un ritratto finito',
        'Uno studio di testa a matita: le masse d\'ombra sono grandi e semplici, solo gli occhi e la bocca sono rifiniti. È il risultato a cui tendere dopo alcune sedute.',
        'giovane',
      ),
    ],
  ),
  Lesson(
    id: 'tavole',
    area: 'Ritratto',
    title: 'Copiare dai maestri',
    subtitle: 'Il metodo delle tavole di Bargue',
    level: 'Intermedio',
    minutes: 120,
    intro: 'Nell\'Ottocento le accademie insegnavano il ritratto facendo copiare tavole come queste, disegnate o scelte da Charles Bargue e Jean-Léon Gérôme: '
        'anche Van Gogh e Picasso si sono formati così. Si copia la tavola alla stessa grandezza, affiancata al foglio, controllando di continuo misure e masse. '
        'Nell\'esercizio la tavola compare come modello, con la griglia.',
    goals: [
      'Copiare un ritratto finito con il metodo dello schema e delle masse.',
      'Allenare l\'occhio a confrontare misure, angoli e valori.',
    ],
    materials: 'Matite HB, 2B, 4B (o carboncino), gomma pane, sfumino; la tavola nel riquadro modello.',
    tips: [
      'Stare a distanza dal foglio ogni tanto: gli errori di proporzione si vedono da lontano.',
      'Copiare per molte sedute la stessa tavola è più utile che copiarne tante in fretta.',
    ],
    mistakes: [
      'Iniziare dagli occhi finiti invece che dallo schema.',
      'Sfumare tutto con lo stesso grigio: servono veri scuri e vere luci.',
    ],
    exercises: [
      'Copiare la prima tavola in tre sedute: schema, masse, modellato.',
      'Copiare una tavola capovolta, poi confrontarla con quella copiata dritta.',
    ],
    plate: 'berretto',
    practicePlate: 'ragazza',
    steps: [
      LessonStep.tavola(
        'Testa di ragazza',
        'Un modellato morbidissimo: quasi nessuna linea di contorno, la forma nasce dai passaggi di tono. Osservare come le palpebre abbassate e il collo restano in mezza luce.',
        'ragazza',
      ),
      LessonStep.tavola(
        'Giovane con berretto',
        'Contrasto forte: il berretto e i capelli sono masse quasi nere che fanno risaltare il volto. La luce frontale lascia poche ombre, ma decise.',
        'berretto',
      ),
      LessonStep.tavola(
        'Giovane di tre quarti',
        'L\'ombra copre metà del volto: lo sguardo si costruisce con il bianco dell\'occhio e il riflesso, i soli punti chiari nella zona scura.',
        'giovane',
      ),
      LessonStep.tavola(
        'Testa di bambino',
        'Nei bambini la fronte è ampia, gli occhi sono più bassi della metà della testa e i tratti morbidi: poche linee, ombre leggere.',
        'bambino',
      ),
      LessonStep.tavola(
        'Il sorriso',
        'Una testa inclinata e vista dall\'alto: lo scorcio accorcia la fronte e allunga i capelli. Le masse dei capelli si disegnano prima, poi il volto.',
        'sorriso',
      ),
      LessonStep.tavola(
        'Profilo con acconciatura',
        'Un profilo delicato, con i capelli raccolti in ciocche lucide: ogni ciocca ha luce, mezzo tono e ombra come un piccolo cilindro.',
        'acconciatura',
      ),
    ],
  ),
];
