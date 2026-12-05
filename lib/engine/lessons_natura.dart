import 'dart:math' as math;
import 'dart:ui';

import 'lesson_core.dart';

// =============================== NATURA ===============================

Path _cloud(double cx, double cy, double w) {
  final h = w * 0.42;
  return curvePath([
    cx - w / 2, cy + h * 0.3, cx - w * 0.42, cy - h * 0.1, cx - w * 0.25, cy - h * 0.35, cx - w * 0.05, cy - h * 0.55,
    cx + w * 0.18, cy - h * 0.4, cx + w * 0.35, cy - h * 0.2, cx + w / 2, cy + h * 0.15, cx + w * 0.3, cy + h * 0.35,
    cx - w * 0.2, cy + h * 0.38,
  ], close: true);
}

final List<Lesson> kNatura = [
  Lesson(
    id: 'paesaggio',
    area: 'Natura',
    title: 'Il paesaggio',
    subtitle: 'Orizzonte, piani e prospettiva aerea',
    level: 'Base',
    minutes: 40,
    intro: 'Un paesaggio è costruito per piani: primo piano, piano intermedio e sfondo. '
        'Orizzonte e punto di fuga danno profondità; la «prospettiva aerea» (cose lontane più chiare e meno definite) fa il resto.',
    goals: ['Scegliere l\'altezza dell\'orizzonte.', 'Organizzare tre piani di profondità.', 'Rendere la distanza con valori più chiari.'],
    tips: ['Non mettere l\'orizzonte a metà: in alto o in basso il disegno è più interessante.'],
    mistakes: ['Tutto con lo stesso dettaglio e la stessa intensità.', 'Alberi lontani grandi come quelli vicini.'],
    exercises: ['Disegnare lo stesso paesaggio con l\'orizzonte in alto e in basso.', 'Fare tre schizzi di soli valori (chiaro, medio, scuro).'],
    steps: [
      LessonStep('Orizzonte e punto di fuga', 'Una linea orizzontale un po\' sopra la metà e un punto di fuga su di essa.', (c, k) {
        ln(c, k.g, 40, 520, 960, 520);
        ci(c, k.solid, 560, 520, 7);
        dash(c, k.g, 240, 980, 560, 520);
        dash(c, k.g, 860, 980, 560, 520);
      }, guide: true),
      LessonStep('Le montagne sullo sfondo', 'Due catene sovrapposte: quella lontana più alta, semplice e chiara.', (c, k) {
        final far = polyPath([40, 470, 180, 330, 290, 420, 420, 270, 560, 430, 700, 300, 860, 440, 960, 380, 960, 520, 40, 520], close: true);
        c.drawPath(polyPath([40, 470, 180, 330, 290, 420, 420, 270, 560, 430, 700, 300, 860, 440, 960, 380]), k.l);
        k.tone(c, far, const Offset(500, 280), const Offset(500, 520), strength: 0.22);
        curve(c, k.l, [40, 500, 200, 440, 380, 490, 560, 450, 760, 500, 960, 470]);
      }),
      LessonStep('Strada e colline', 'La strada segue le linee di fuga; le colline del piano intermedio sono più scure delle montagne.', (c, k) {
        curve(c, k.b, [260, 980, 420, 760, 520, 600, 555, 525]);
        curve(c, k.b, [840, 980, 700, 760, 600, 600, 565, 525]);
        final hillL = curvePath([40, 640, 200, 595, 360, 620, 470, 700, 40, 760], close: true);
        c.drawPath(curvePath([40, 640, 200, 595, 360, 620, 470, 700]), k.l);
        k.hatch(c, hillL, gap: 12, angle: -0.3, strength: 0.45);
        curve(c, k.l, [690, 640, 800, 600, 960, 610]);
      }),
      LessonStep('Alberi in prospettiva', 'Alberi lungo la strada: grandi e dettagliati davanti, piccoli e sfumati verso il fondo.', (c, k) {
        for (final t in const [[880.0, 870.0, 95.0], [770.0, 705.0, 60.0], [690.0, 612.0, 38.0], [632.0, 560.0, 22.0]]) {
          final x = t[0], y = t[1], s = t[2];
          ln(c, k.l, x, y, x, y - s * 1.2);
          final crown = ciPath(x, y - s * 1.75, s * 0.75);
          c.drawPath(crown, k.l);
          k.hatch(c, crown, gap: math.max(6, s / 8), cross: s > 50, strength: 0.6);
        }
      }),
      LessonStep('Cielo e luce', 'Il sole indica la direzione della luce; le nuvole vicino all\'orizzonte sono piccole e schiacciate.', (c, k) {
        ci(c, k.l, 200, 170, 58);
        c.drawPath(_cloud(650, 180, 240), k.l);
        c.drawPath(_cloud(360, 300, 130), k.t);
        c.drawPath(_cloud(820, 340, 90), k.t);
      }),
    ],
  ),
  Lesson(
    id: 'nuvole',
    area: 'Natura',
    title: 'Cielo e nuvole',
    subtitle: 'Cumuli, luce e prospettiva del cielo',
    level: 'Base',
    minutes: 25,
    intro: 'Le nuvole sono volumi morbidi illuminati dal sole: in alto sono chiare e gonfie, in basso più piatte e in ombra. '
        'Anche il cielo ha una prospettiva: le nuvole si rimpiccioliscono e si schiacciano verso l\'orizzonte.',
    goals: ['Costruire un cumulo con masse arrotondate.', 'Dare luce e ombra alle nuvole.', 'Organizzare il cielo in profondità.'],
    mistakes: ['Nuvole come contorni chiusi a fumetto.', 'Base della nuvola arrotondata: di solito è piatta.'],
    exercises: ['Disegnare il cielo dalla finestra ogni giorno per una settimana.', 'Disegnare nuvole al tramonto, con la luce dal basso.'],
    steps: [
      LessonStep('Le masse', 'Un cumulo è un insieme di cerchi di diverse dimensioni, più grandi in alto, con la base piatta.', (c, k) {
        for (final p in const [[380.0, 420.0, 110.0], [520.0, 360.0, 140.0], [660.0, 420.0, 110.0], [450.0, 480.0, 90.0], [600.0, 490.0, 95.0]]) {
          ci(c, k.g, p[0], p[1], p[2]);
        }
        ln(c, k.g, 280, 560, 760, 560);
      }, guide: true),
      LessonStep('Il contorno morbido', 'Seguire il bordo esterno delle masse con una linea leggera e mossa, senza chiudere con un tratto deciso.', (c, k) {
        curve(c, k.l, [280, 555, 270, 450, 330, 340, 430, 300, 470, 230, 570, 220, 640, 290, 720, 330, 770, 430, 760, 555]);
      }),
      LessonStep('Luce e ombra', 'Con il sole in alto a sinistra, le masse sono chiare in alto e grigie in basso e a destra.', (c, k) {
        final cl = curvePath([280, 555, 270, 450, 330, 340, 430, 300, 470, 230, 570, 220, 640, 290, 720, 330, 770, 430, 760, 555], close: true);
        k.tone(c, cl, const Offset(620, 560), const Offset(480, 330), strength: 0.5);
        for (final p in const [[450.0, 480.0, 90.0], [600.0, 490.0, 95.0]]) {
          k.tone(c, ciPath(p[0], p[1], p[2]), Offset(p[0] + 40, p[1] + 60), Offset(p[0] - 30, p[1] - 40), strength: 0.3);
        }
      }),
      LessonStep('Il cielo in profondità', 'Aggiungere nuvole più piccole e schiacciate verso l\'orizzonte e sfumare il cielo più scuro in alto.', (c, k) {
        for (final p in const [[200.0, 720.0, 160.0], [520.0, 760.0, 110.0], [780.0, 700.0, 140.0], [380.0, 830.0, 70.0], [680.0, 840.0, 60.0]]) {
          c.save();
          c.translate(p[0], p[1]);
          c.scale(1, 0.55);
          c.drawPath(_cloud(0, 0, p[2]), k.t);
          c.restore();
        }
        ln(c, k.g, 40, 900, 960, 900);
        k.tone(c, Path()..addRect(const Rect.fromLTWH(40, 40, 920, 860)), const Offset(500, 40), const Offset(500, 700), strength: 0.14);
      }),
    ],
  ),
  Lesson(
    id: 'acqua',
    area: 'Natura',
    title: 'Acqua e riflessi',
    subtitle: 'Lago, onde e specchiature',
    level: 'Intermedio',
    minutes: 30,
    intro: 'L\'acqua calma è uno specchio: riflette gli oggetti capovolti, sulla stessa verticale. '
        'Le piccole onde spezzano il riflesso in tante linee orizzontali.',
    goals: ['Costruire un riflesso capovolto.', 'Rendere le increspature con linee orizzontali.'],
    mistakes: ['Riflesso spostato di lato: sta esattamente sotto l\'oggetto.', 'Linee dell\'acqua oblique: sull\'acqua ferma sono orizzontali.'],
    exercises: ['Disegnare un albero sulla riva con il suo riflesso.', 'Disegnare una barca su acqua mossa.'],
    steps: [
      LessonStep('La riva', 'Una linea orizzontale per la riva, con un albero e una collina sopra.', (c, k) {
        ln(c, k.b, 40, 500, 960, 500);
        curve(c, k.l, [40, 470, 250, 380, 450, 450, 600, 500]);
        ln(c, k.l, 700, 500, 700, 380);
        ci(c, k.l, 700, 300, 90);
      }),
      LessonStep('Il riflesso capovolto', 'Ripetere le forme capovolte sotto la riva, alla stessa distanza: il riflesso è leggermente più scuro.', (c, k) {
        curve(c, k.t, [40, 530, 250, 620, 450, 550, 600, 500]);
        ln(c, k.t, 700, 500, 700, 620);
        ci(c, k.t, 700, 700, 90);
      }),
      LessonStep('Le increspature', 'Spezzare il riflesso con trattini orizzontali, più lunghi e distanziati in primo piano.', (c, k) {
        final rnd = math.Random(5);
        for (var i = 0; i < 30; i++) {
          final y = 520 + math.pow(i / 30, 1.3) * 440;
          final len = 40 + i * 4.0;
          final x = 60 + rnd.nextDouble() * (880 - len);
          ln(c, k.t, x, y.toDouble(), x + len, y.toDouble());
        }
        k.hatch(c, ciPath(700, 700, 90), angle: 0, gap: 9, strength: 0.5);
      }),
      LessonStep('Luce sull\'acqua', 'Lasciare una scia chiara dove si riflette il cielo e scurire il riflesso delle cose scure.', (c, k) {
        k.tone(c, curvePath([40, 530, 250, 620, 450, 550, 600, 500, 40, 500], close: true), const Offset(250, 600), const Offset(250, 500), strength: 0.4);
        k.tone(c, Path()..addRect(const Rect.fromLTWH(40, 500, 920, 460)), const Offset(500, 960), const Offset(500, 640), strength: 0.3);
      }),
    ],
  ),
  Lesson(
    id: 'rocce',
    area: 'Natura',
    title: 'Rocce e montagne',
    subtitle: 'Volumi sfaccettati',
    level: 'Intermedio',
    minutes: 30,
    intro: 'Rocce e montagne sono volumi con facce piane: si disegnano con linee spezzate e si danno luce e ombra faccia per faccia.',
    goals: ['Costruire una roccia come un solido sfaccettato.', 'Distinguere facce illuminate e in ombra.'],
    mistakes: ['Contorni morbidi e arrotondati come cuscini.', 'Tutte le facce con la stessa ombra.'],
    exercises: ['Disegnare tre sassi raccolti in giardino.', 'Disegnare una catena di montagne con la neve sulle cime.'],
    steps: [
      LessonStep('La sagoma spezzata', 'Disegnare il profilo della montagna con segmenti dritti di lunghezza diversa.', (c, k) {
        poly(c, k.b, [60, 760, 250, 420, 330, 470, 470, 220, 600, 400, 680, 360, 940, 760]);
        ln(c, k.l, 60, 760, 940, 760);
      }),
      LessonStep('Le facce', 'Dalle cime scendere con linee di cresta: dividono le facce rivolte alla luce da quelle in ombra.', (c, k) {
        poly(c, k.l, [470, 220, 520, 480, 480, 760]);
        poly(c, k.l, [250, 420, 280, 600, 230, 760]);
        poly(c, k.l, [680, 360, 700, 560, 760, 760]);
      }),
      LessonStep('Le ombre', 'Con la luce da sinistra, tratteggiare le facce a destra delle creste.', (c, k) {
        k.hatch(c, polyPath([470, 220, 600, 400, 680, 360, 700, 560, 760, 760, 480, 760, 520, 480], close: true), gap: 10, strength: 0.6);
        k.hatch(c, polyPath([250, 420, 330, 470, 280, 600, 230, 760, 250, 600], close: true), gap: 10, strength: 0.6);
        k.hatch(c, polyPath([680, 360, 940, 760, 760, 760, 700, 560], close: true), gap: 8, cross: true, strength: 0.7);
      }),
      LessonStep('Neve e sassi in primo piano', 'Lasciare bianche le cime innevate con un bordo frastagliato; in primo piano qualche sasso più dettagliato.', (c, k) {
        poly(c, k.t, [400, 330, 430, 300, 470, 330, 500, 300, 540, 330]);
        for (final p in const [[200.0, 840.0, 90.0], [380.0, 870.0, 60.0], [780.0, 850.0, 110.0]]) {
          final r = polyPath([p[0] - p[2], p[1] + 30, p[0] - p[2] * 0.6, p[1] - 30, p[0], p[1] - 45, p[0] + p[2] * 0.7, p[1] - 20, p[0] + p[2], p[1] + 30], close: true);
          c.drawPath(r, k.l);
          k.hatch(c, polyPath([p[0], p[1] - 45, p[0] + p[2] * 0.7, p[1] - 20, p[0] + p[2], p[1] + 30, p[0] + p[2] * 0.1, p[1] + 30], close: true), gap: 8, strength: 0.6);
        }
      }),
    ],
  ),
  Lesson(
    id: 'albero',
    area: 'Natura',
    title: 'L\'albero',
    subtitle: 'Tronco, rami e chioma',
    level: 'Base',
    minutes: 35,
    intro: 'Un albero cresce per biforcazioni: il tronco si divide in rami, i rami in rametti, sempre più sottili. '
        'La chioma si costruisce a masse illuminate e in ombra, non foglia per foglia.',
    goals: ['Disegnare la struttura dei rami.', 'Costruire la chioma a masse.', 'Dare volume con luce e ombra.'],
    tips: ['Lasciare buchi nella chioma: il cielo tra le foglie rende l\'albero credibile.'],
    mistakes: ['Rami che non si assottigliano.', 'Chioma come una nuvola uniforme.'],
    exercises: ['Disegnare un albero d\'inverno, solo rami.', 'Disegnare un pino, un salice e una quercia.'],
    steps: [
      LessonStep('Il tronco', 'Due linee che si allargano verso il basso, con le radici che si aprono a terra.', (c, k) {
        k.taper(c, [470, 560, 465, 700, 455, 840, 400, 905], 10);
        k.taper(c, [530, 560, 535, 700, 548, 840, 610, 905], 10);
        ln(c, k.g, 300, 905, 720, 905);
      }),
      LessonStep('I rami', 'Dalla cima del tronco partono rami a Y, che si dividono ancora diventando più sottili.', (c, k) {
        k.taper(c, [480, 580, 430, 480, 360, 400, 300, 350], 18);
        k.taper(c, [520, 580, 570, 470, 640, 390, 700, 330], 18);
        k.taper(c, [500, 570, 505, 450, 495, 330], 16);
        k.taper(c, [400, 440, 420, 380, 410, 300], 9);
        k.taper(c, [620, 420, 610, 350, 640, 280], 9);
        k.taper(c, [340, 385, 300, 380, 260, 330], 6);
        k.taper(c, [660, 375, 720, 380, 760, 340], 6);
      }),
      LessonStep('Le masse della chioma', 'Attorno ai rami, forme tondeggianti sovrapposte: i gruppi di foglie.', (c, k) {
        for (final p in const [[320.0, 340.0, 100.0], [500.0, 260.0, 140.0], [690.0, 330.0, 110.0], [420.0, 420.0, 90.0], [600.0, 420.0, 95.0]]) {
          ci(c, k.g, p[0], p[1], p[2]);
        }
      }, guide: true),
      LessonStep('Il contorno a foglie', 'Unire le masse con un contorno mosso a piccole onde, lasciando qualche apertura per il cielo.', (c, k) {
        final path = Path();
        for (var i = 0; i <= 90; i++) {
          final a = i / 90 * math.pi * 2;
          final r = 250 + 20 * math.sin(a * 11) + 30 * math.cos(a * 2);
          final pt = Offset(505 + math.cos(a) * r * 1.05, 330 + math.sin(a) * r * 0.72);
          if (i == 0) {
            path.moveTo(pt.dx, pt.dy);
          } else {
            path.lineTo(pt.dx, pt.dy);
          }
        }
        c.drawPath(path..close(), k.l);
      }),
      LessonStep('Ombra e corteccia', 'Scurire la parte bassa delle masse e il lato destro; segni verticali sul tronco e ombra a terra.', (c, k) {
        for (final p in const [[320.0, 340.0, 100.0], [500.0, 260.0, 140.0], [690.0, 330.0, 110.0], [420.0, 420.0, 90.0], [600.0, 420.0, 95.0]]) {
          k.hatch(c, ciPath(p[0] + p[2] * 0.25, p[1] + p[2] * 0.3, p[2] * 0.75), gap: 9, strength: 0.5);
        }
        for (var i = 0; i < 5; i++) {
          k.taper(c, [482.0 + i * 9, 640.0 + i * 20, 484.0 + i * 9, 720.0 + i * 20, 482.0 + i * 9, 800.0 + i * 10], 4);
        }
        k.tone(c, ovPath(520, 910, 440, 44), const Offset(400, 910), const Offset(740, 910), strength: 0.5);
      }),
    ],
  ),
  Lesson(
    id: 'fiore',
    area: 'Natura',
    title: 'Il fiore',
    subtitle: 'Una margherita passo per passo',
    level: 'Base',
    minutes: 25,
    intro: 'I fiori hanno una struttura regolare attorno a un centro. Un cerchio guida aiuta a dare ai petali la stessa lunghezza; '
        'piccole variazioni li rendono naturali.',
    goals: ['Organizzare i petali con un cerchio guida.', 'Disegnare stelo e foglie con le nervature.'],
    mistakes: ['Petali identici come un timbro.', 'Stelo dritto come un righello.'],
    exercises: ['Disegnare la stessa margherita vista di lato (i petali diventano ellissi).', 'Disegnare un girasole e un tulipano.'],
    steps: [
      LessonStep('Centro e cerchio guida', 'Un piccolo cerchio per il centro e un cerchio leggero dove finiscono i petali.', (c, k) {
        ci(c, k.l, 500, 380, 60);
        ci(c, k.g, 500, 380, 210);
      }),
      LessonStep('I petali', 'Petali a mandorla dal centro al cerchio guida, regolari ma non identici.', (c, k) {
        for (var i = 0; i < 14; i++) {
          final a = i * math.pi / 7 + (i.isEven ? 0.02 : -0.03);
          c.drawPath(leaf(pol(500, 380, 62, a), pol(500, 380, 200.0 + (i % 3) * 8, a + 0.04), 30), k.l);
        }
      }),
      LessonStep('Stelo e foglie', 'Lo stelo curva sotto il peso del fiore; due foglie con la nervatura centrale.', (c, k) {
        curve(c, k.l, [492, 590, 480, 720, 470, 960]);
        curve(c, k.l, [508, 590, 497, 720, 488, 960]);
        c.drawPath(leaf(const Offset(478, 780), const Offset(300, 690), 55), k.l);
        curve(c, k.t, [478, 780, 390, 740, 300, 690]);
        c.drawPath(leaf(const Offset(485, 860), const Offset(660, 780), 50), k.l);
        curve(c, k.t, [485, 860, 570, 830, 660, 780]);
      }),
      LessonStep('Dettagli e ombre', 'Puntini sul centro, una linea su ogni petalo, ombra dove i petali si sovrappongono.', (c, k) {
        for (var i = 0; i < 40; i++) {
          final a = i * 2.4;
          final r = 6 + math.sqrt(i) * 8.0;
          ci(c, k.solid, 500 + math.cos(a) * r, 380 + math.sin(a) * r, 3.2);
        }
        k.tone(c, ciPath(500, 380, 60), const Offset(540, 420), const Offset(470, 350), strength: 0.5);
        for (var i = 0; i < 14; i++) {
          final a = i * math.pi / 7;
          c.drawLine(pol(500, 380, 90, a + 0.03), pol(500, 380, 165, a + 0.04), k.t);
          k.tone(c, leaf(pol(500, 380, 62, a), pol(500, 380, 130, a + 0.04), 22), pol(500, 380, 62, a), pol(500, 380, 120, a), strength: 0.3);
        }
      }),
    ],
  ),
  Lesson(
    id: 'pianta',
    area: 'Natura',
    title: 'La pianta in vaso',
    subtitle: 'Foglie di forme diverse',
    level: 'Base',
    minutes: 25,
    intro: 'Una pianta in vaso è un ottimo esercizio per le foglie: ognuna si costruisce dalla nervatura centrale, poi il contorno.',
    goals: ['Disegnare foglie in direzioni diverse.', 'Collegare le foglie agli steli in modo naturale.'],
    mistakes: ['Foglie tutte uguali e tutte di fronte.', 'Vaso con il bordo dritto: l\'apertura è un\'ellisse.'],
    exercises: ['Disegnare una foglia di scorcio, vista dalla punta.', 'Disegnare una pianta grassa con le sue foglie spesse.'],
    steps: [
      LessonStep('Il vaso', 'Un trapezio più largo in alto, con il bordo come una fascia e un\'ellisse per l\'apertura.', (c, k) {
        poly(c, k.b, [340, 640, 660, 640, 615, 930, 385, 930], close: true);
        c.drawRect(const Rect.fromLTWH(325, 600, 350, 50), k.l);
        ov(c, k.l, 500, 600, 350, 40);
      }),
      LessonStep('Gli steli', 'Dal centro partono steli curvi che si aprono a ventaglio.', (c, k) {
        for (final s in const [[470.0, 450.0, 380.0, 330.0], [520.0, 430.0, 560.0, 250.0], [600.0, 480.0, 700.0, 380.0], [420.0, 520.0, 300.0, 480.0], [580.0, 560.0, 710.0, 540.0]]) {
          curve(c, k.l, [500, 600, s[0], s[1], s[2], s[3]]);
        }
      }),
      LessonStep('Le foglie', 'In cima a ogni stelo una foglia; la nervatura continua lo stelo.', (c, k) {
        for (final f in const [[380.0, 330.0, 270.0, 180.0, 70.0], [560.0, 250.0, 590.0, 90.0, 60.0], [700.0, 380.0, 860.0, 300.0, 65.0], [300.0, 480.0, 140.0, 440.0, 55.0], [710.0, 540.0, 880.0, 560.0, 45.0]]) {
          c.drawPath(leaf(Offset(f[0], f[1]), Offset(f[2], f[3]), f[4]), k.b);
        }
      }),
      LessonStep('Nervature e ombre', 'Nervatura centrale e secondarie oblique; mezza foglia in ombra.', (c, k) {
        for (final f in const [[380.0, 330.0, 270.0, 180.0, 70.0], [560.0, 250.0, 590.0, 90.0, 60.0], [700.0, 380.0, 860.0, 300.0, 65.0], [300.0, 480.0, 140.0, 440.0, 55.0], [710.0, 540.0, 880.0, 560.0, 45.0]]) {
          final a = Offset(f[0], f[1]), b = Offset(f[2], f[3]);
          c.drawLine(a, b, k.t);
          final d = b - a;
          final n = Offset(-d.dy, d.dx) / d.distance;
          for (final t in [0.25, 0.45, 0.65]) {
            final m = Offset.lerp(a, b, t)!;
            c.drawLine(m, m + d * 0.12 + n * f[4] * 0.6, k.t);
            c.drawLine(m, m + d * 0.12 - n * f[4] * 0.6, k.t);
          }
          final mid = Offset.lerp(a, b, 0.5)!;
          final half = Path()
            ..moveTo(a.dx, a.dy)
            ..quadraticBezierTo(mid.dx - n.dx * f[4] * 2, mid.dy - n.dy * f[4] * 2, b.dx, b.dy)
            ..close();
          k.hatch(c, half, gap: 7, strength: 0.5);
        }
        k.tone(c, polyPath([520, 640, 660, 640, 615, 930, 520, 930], close: true), const Offset(640, 780), const Offset(520, 780), strength: 0.5);
      }),
    ],
  ),
  Lesson(
    id: 'gatto',
    area: 'Natura',
    title: 'Il gatto seduto',
    subtitle: 'Animali con forme semplici',
    level: 'Intermedio',
    minutes: 35,
    intro: 'Quasi tutti gli animali si costruiscono con cerchi e ovali. Il gatto seduto è una pera: testa tonda in alto, corpo a goccia sotto.',
    goals: ['Costruire l\'animale con forme semplici.', 'Rendere il pelo con tratti che seguono la forma.'],
    tips: ['Le orecchie sono triangoli con la base larga, ai lati della testa.'],
    mistakes: ['Occhi umani: quelli del gatto sono grandi, con la pupilla verticale.', 'Pelo disegnato a caso, senza seguire il volume.'],
    exercises: ['Disegnare il gatto sdraiato partendo da ovali.', 'Disegnare la testa di gatto di profilo.'],
    steps: [
      LessonStep('Testa e corpo', 'Un cerchio per la testa e un grande ovale sotto, più largo in basso.', (c, k) {
        ci(c, k.g, 470, 300, 110);
        ov(c, k.g, 510, 640, 340, 420);
      }, guide: true),
      LessonStep('Orecchie e contorno', 'Due orecchie triangolari e il contorno morbido che unisce testa e corpo.', (c, k) {
        poly(c, k.b, [385, 235, 380, 120, 455, 195]);
        poly(c, k.b, [500, 192, 580, 130, 568, 245]);
        curve(c, k.b, [372, 300, 380, 380, 360, 480, 340, 640, 360, 800, 420, 845]);
        curve(c, k.b, [570, 340, 620, 420, 670, 520, 690, 660, 660, 800, 600, 845]);
        curve(c, k.b, [380, 230, 420, 195, 470, 190, 520, 195, 565, 240, 580, 300, 570, 340]);
      }),
      LessonStep('Il muso', 'Occhi a mandorla con la pupilla verticale, naso triangolare, bocca a Y e baffi lunghi.', (c, k) {
        for (final x in [430.0, 520.0]) {
          c.drawPath(eyeShape(x, 290, 56), k.l);
          ov(c, k.solid, x, 288, 9, 26);
        }
        c.drawPath(polyPath([463, 330, 487, 330, 475, 344], close: true), k.solid);
        ln(c, k.t, 475, 344, 475, 357);
        curve(c, k.t, [452, 366, 465, 362, 475, 357, 485, 362, 498, 366]);
        for (final dy in [-8.0, 4.0, 16.0]) {
          k.taper(c, [440, 345 + dy, 380, 338 + dy * 1.6, 320, 335 + dy * 2.4], 3);
          k.taper(c, [510, 345 + dy, 570, 338 + dy * 1.6, 630, 335 + dy * 2.4], 3);
        }
      }),
      LessonStep('Zampe e coda', 'Le zampe anteriori scendono dritte dal petto; la coda si avvolge sul davanti.', (c, k) {
        curve(c, k.l, [440, 520, 438, 700, 435, 820]);
        curve(c, k.l, [492, 520, 492, 700, 492, 820]);
        ov(c, k.l, 462, 832, 72, 32);
        ov(c, k.l, 548, 832, 72, 32);
        curve(c, k.b, [660, 780, 730, 860, 640, 885, 500, 880, 380, 862]);
        curve(c, k.l, [650, 800, 690, 850, 630, 860, 500, 855, 380, 845]);
      }),
      LessonStep('Pelo e ombre', 'Tratti corti che seguono la forma del corpo; strisce curve; ombra sotto la testa e sul lato.', (c, k) {
        for (var i = 0; i < 5; i++) {
          k.taper(c, [600.0 + i * 12, 520.0 + i * 55, 640.0 + i * 10, 545.0 + i * 55, 668.0 + i * 6, 580.0 + i * 55], 8);
        }
        for (final x in [445.0, 472.0, 500.0]) {
          k.taper(c, [x, 205, x + 6, 228, x, 250], 6);
        }
        k.tone(c, ovPath(510, 640, 340, 420), const Offset(680, 640), const Offset(530, 640), strength: 0.45);
        k.tone(c, ovPath(470, 430, 200, 60), const Offset(470, 410), const Offset(470, 450), strength: 0.4);
      }),
    ],
  ),
  Lesson(
    id: 'cane',
    area: 'Natura',
    title: 'Il cane',
    subtitle: 'Di profilo, in piedi',
    level: 'Intermedio',
    minutes: 35,
    intro: 'Il corpo del cane si costruisce con tre volumi: torace (grande), bacino (più piccolo) e testa con il muso. '
        'Le zampe hanno articolazioni che si piegano in modo diverso dalle nostre: il «ginocchio» posteriore è in realtà il tallone.',
    goals: ['Costruire il cane con tre volumi.', 'Disegnare le zampe con le articolazioni corrette.'],
    mistakes: ['Zampe posteriori dritte come bastoni.', 'Muso attaccato senza collo.'],
    exercises: ['Disegnare il cane seduto e sdraiato.', 'Disegnare razze diverse: bassotto, levriero, pastore.'],
    steps: [
      LessonStep('Tre volumi', 'Un cerchio grande per il torace, uno più piccolo per il bacino, un cerchio per la testa con un rettangolo per il muso.', (c, k) {
        ci(c, k.g, 380, 480, 120);
        ci(c, k.g, 680, 500, 95);
        ci(c, k.g, 230, 290, 75);
        c.drawRRect(RRect.fromLTRBR(110, 285, 200, 345, const Radius.circular(20)), k.g);
      }, guide: true),
      LessonStep('Collo e dorso', 'Collegare testa e torace con il collo; il dorso unisce torace e bacino con una linea quasi dritta; la pancia sale verso il bacino.', (c, k) {
        curve(c, k.b, [260, 225, 320, 300, 400, 360, 560, 400, 700, 405, 770, 440]);
        curve(c, k.b, [270, 360, 290, 470, 340, 590, 480, 580, 600, 560, 640, 580]);
      }),
      LessonStep('Le zampe', 'Davanti: spalla, gomito, polso e piede. Dietro: coscia, ginocchio in avanti, tallone indietro, piede.', (c, k) {
        poly(c, k.l, [360, 560, 340, 700, 350, 820, 330, 850]);
        poly(c, k.l, [420, 570, 410, 700, 420, 820, 400, 850]);
        poly(c, k.l, [660, 560, 710, 660, 660, 760, 680, 850]);
        poly(c, k.l, [740, 540, 780, 650, 740, 760, 760, 850]);
        for (final p in const [[340.0, 700.0], [410.0, 700.0], [710.0, 660.0], [660.0, 760.0], [780.0, 650.0], [740.0, 760.0]]) {
          ci(c, k.g, p[0], p[1], 10);
        }
      }),
      LessonStep('Testa e coda', 'Orecchio, occhio, naso all\'estremità del muso; coda che continua la linea del dorso.', (c, k) {
        curve(c, k.b, [200, 230, 150, 245, 120, 285, 110, 320, 140, 345, 200, 350, 250, 360]);
        c.drawPath(leaf(const Offset(250, 225), const Offset(290, 340), 30), k.l);
        ci(c, k.solid, 205, 275, 9);
        ov(c, k.solid, 113, 300, 22, 18);
        k.taper(c, [770, 440, 830, 400, 870, 330], 14);
      }),
      LessonStep('Pelo e ombre', 'Ombreggiare la pancia, l\'interno delle zampe e la parte sotto il collo; tratti di pelo sul petto.', (c, k) {
        k.tone(c, curvePath([290, 470, 340, 590, 480, 580, 600, 560, 640, 580, 600, 480, 400, 470], close: true), const Offset(450, 590), const Offset(450, 480), strength: 0.45);
        for (var i = 0; i < 6; i++) {
          k.taper(c, [270.0 + i * 6, 400.0 + i * 25, 280.0 + i * 6, 420.0 + i * 25, 275.0 + i * 6, 440.0 + i * 25], 6);
        }
      }),
    ],
  ),
  Lesson(
    id: 'uccello',
    area: 'Natura',
    title: 'L\'uccellino',
    subtitle: 'Su un ramo',
    level: 'Base',
    minutes: 25,
    intro: 'Un uccellino è un ovale per il corpo e un cerchio per la testa. Becco, ala e coda si aggiungono a queste due forme.',
    goals: ['Costruire l\'uccello con due forme.', 'Disegnare penne a gruppi.'],
    tips: ['L\'occhio va un po\' sopra la linea del becco.'],
    mistakes: ['Ala staccata dal corpo.', 'Zampe che non toccano il ramo.'],
    exercises: ['Disegnare l\'uccellino in volo con le ali aperte.', 'Disegnare un passero, un pettirosso e una cinciallegra.'],
    steps: [
      LessonStep('Corpo e testa', 'Un ovale inclinato per il corpo e un cerchio in alto a sinistra per la testa.', (c, k) {
        c.save();
        c.translate(540, 560);
        c.rotate(-0.35);
        ov(c, k.g, 0, 0, 400, 260);
        c.restore();
        ci(c, k.g, 340, 420, 95);
      }, guide: true),
      LessonStep('Contorno, becco e occhio', 'Unire testa e corpo con un contorno morbido; becco a triangolo e occhio tondo con il riflesso.', (c, k) {
        curve(c, k.b, [260, 400, 300, 335, 380, 330, 430, 380, 520, 420, 640, 470, 740, 560, 720, 630, 600, 690, 470, 680, 370, 600, 320, 510, 260, 450, 260, 400]);
        c.drawPath(polyPath([262, 410, 185, 438, 262, 455], close: true), k.solid);
        ci(c, k.solid, 318, 400, 15);
        ci(c, Paint()..color = const Color(0xFFFFFFFF), 323, 395, 5);
      }),
      LessonStep('Ala e coda', 'L\'ala è una grande goccia verso la coda; la coda un ventaglio di penne.', (c, k) {
        curve(c, k.l, [420, 500, 540, 450, 680, 500, 760, 560, 620, 600, 460, 580], close: true);
        poly(c, k.l, [710, 620, 900, 700, 880, 740, 720, 660]);
        poly(c, k.l, [700, 640, 870, 760, 840, 790, 690, 670]);
      }),
      LessonStep('Zampe e ramo', 'Due zampe sottili che si aggrappano a un ramo diagonale.', (c, k) {
        ln(c, k.l, 500, 670, 490, 760);
        ln(c, k.l, 560, 680, 560, 760);
        k.taper(c, [150, 820, 400, 760, 700, 740, 950, 700], 34);
      }),
      LessonStep('Penne e ombre', 'File di penne a squame sull\'ala, ombra sotto il corpo e sul ramo.', (c, k) {
        for (var i = 0; i < 4; i++) {
          c.drawArc(Rect.fromCircle(center: Offset(470 + i * 55.0, 515 + i * 6.0), radius: 26), 0, math.pi, false, k.t);
        }
        for (var i = 0; i < 4; i++) {
          k.taper(c, [560 + i * 40.0, 560, 640 + i * 35.0, 575, 720 + i * 20.0, 585], 6);
        }
        k.tone(c, curvePath([370, 600, 470, 680, 600, 690, 720, 630, 600, 600], close: true), const Offset(540, 690), const Offset(540, 600), strength: 0.5);
      }),
    ],
  ),
  Lesson(
    id: 'farfalla',
    area: 'Natura',
    title: 'La farfalla',
    subtitle: 'Simmetria e decorazioni',
    level: 'Base',
    minutes: 25,
    intro: 'La farfalla è un esercizio di simmetria: un corpo centrale e quattro ali, due grandi in alto e due più piccole in basso, '
        'con disegni che si ripetono a specchio.',
    goals: ['Costruire la simmetria con un asse.', 'Decorare le ali in modo speculare.'],
    mistakes: ['Ali diverse tra loro: usare l\'asse e misurare.', 'Corpo troppo piccolo.'],
    exercises: ['Disegnare una farfalla vista di lato, con le ali chiuse.', 'Inventare le decorazioni di tre farfalle diverse.'],
    steps: [
      LessonStep('Asse e corpo', 'Un asse verticale e il corpo: testa, torace e addome allungato.', (c, k) {
        dash(c, k.g, 500, 80, 500, 920);
        ci(c, k.l, 500, 290, 24);
        ov(c, k.l, 500, 360, 40, 90);
        ov(c, k.l, 500, 520, 34, 230);
      }),
      LessonStep('Le ali superiori', 'Due grandi ali triangolari arrotondate, uguali a specchio.', (c, k) {
        for (final s in [-1.0, 1.0]) {
          curve(c, k.b, [500 + s * 18, 330, 500 + s * 220, 160, 500 + s * 400, 170, 500 + s * 390, 360, 500 + s * 220, 470, 500 + s * 20, 430]);
        }
      }),
      LessonStep('Le ali inferiori', 'Ali più piccole e tondeggianti sotto le prime.', (c, k) {
        for (final s in [-1.0, 1.0]) {
          curve(c, k.b, [500 + s * 20, 440, 500 + s * 240, 480, 500 + s * 320, 620, 500 + s * 230, 760, 500 + s * 80, 700, 500 + s * 18, 560]);
        }
      }),
      LessonStep('Antenne e venature', 'Antenne sottili con la punta ingrossata; venature che partono dal corpo e si aprono a ventaglio.', (c, k) {
        for (final s in [-1.0, 1.0]) {
          curve(c, k.t, [500 + s * 10, 270, 500 + s * 60, 180, 500 + s * 120, 110]);
          ci(c, k.solid, 500 + s * 122, 108, 9);
          for (final t in [0.0, 1.0, 2.0, 3.0]) {
            curve(c, k.t, [500 + s * 25, 360, 500 + s * (150 + t * 50), 300 - t * 25, 500 + s * (300 + t * 20), 230 + t * 40]);
          }
          for (final t in [0.0, 1.0, 2.0]) {
            curve(c, k.t, [500 + s * 25, 470, 500 + s * (140 + t * 40), 560 + t * 30, 500 + s * (200 + t * 30), 680 - t * 20]);
          }
        }
      }),
      LessonStep('Decorazioni', 'Macchie e occhi sulle ali, uguali a specchio; bordo scuro con puntini chiari.', (c, k) {
        for (final s in [-1.0, 1.0]) {
          ci(c, k.l, 500 + s * 300, 260, 48);
          ci(c, k.solid, 500 + s * 300, 260, 20);
          ci(c, k.l, 500 + s * 230, 640, 40);
          final rim = Path.combine(
            PathOperation.difference,
            curvePath([500 + s * 18, 330, 500 + s * 220, 160, 500 + s * 400, 170, 500 + s * 390, 360, 500 + s * 220, 470, 500 + s * 20, 430], close: true),
            curvePath([500 + s * 40, 340, 500 + s * 220, 200, 500 + s * 360, 210, 500 + s * 350, 350, 500 + s * 215, 435, 500 + s * 40, 410], close: true),
          );
          k.hatch(c, rim, gap: 6, cross: true, strength: 0.7);
          k.tone(c, ovPath(500, 520, 34, 230), const Offset(490, 520), const Offset(515, 520), strength: 0.5);
        }
      }),
    ],
  ),
];
