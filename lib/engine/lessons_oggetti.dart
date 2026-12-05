import 'dart:math' as math;
import 'dart:ui';

import 'lesson_core.dart';

// ============================ NATURA MORTA ============================

final List<Lesson> kNaturaMorta = [
  Lesson(
    id: 'mela',
    area: 'Natura morta',
    title: 'La mela',
    subtitle: 'Volume, ombra propria e portata',
    level: 'Base',
    minutes: 25,
    intro: 'La mela è la sfera «imperfetta» per eccellenza: serve a esercitare le cinque zone di luce '
        '(luce, mezzatinta, ombra propria, luce riflessa, ombra portata) su una forma naturale.',
    goals: ['Riconoscere le cinque zone di luce.', 'Disegnare l\'ombra portata coerente con la luce.'],
    mistakes: ['Contorno nero tutto intorno.', 'Ombra portata staccata dall\'oggetto.', 'Dimenticare la luce riflessa dal piano.'],
    exercises: ['Disegnare la mela con la luce da tre direzioni diverse.', 'Disegnare una pera e un limone con lo stesso metodo.'],
    steps: [
      LessonStep('La forma', 'Un cerchio leggermente schiacciato, più largo in alto, con un incavo dove nasce il picciolo.', (c, k) {
        curve(c, k.b, [500, 330, 600, 270, 720, 320, 760, 470, 720, 640, 610, 730, 500, 715, 390, 730, 280, 640, 240, 470, 280, 320, 400, 270, 500, 330]);
      }),
      LessonStep('Picciolo e foglia', 'Il picciolo esce dall\'incavo, leggermente inclinato; una foglia con la nervatura.', (c, k) {
        k.taper(c, [500, 335, 505, 280, 525, 230], 14);
        c.drawPath(leaf(const Offset(515, 260), const Offset(660, 190), 45), k.l);
        curve(c, k.t, [515, 260, 590, 225, 660, 190]);
      }),
      LessonStep('Piano e luce', 'Segnare il piano d\'appoggio e decidere la direzione della luce: qui viene dall\'alto a sinistra.', (c, k) {
        ln(c, k.g, 60, 730, 940, 730);
        dash(c, k.g, 120, 90, 380, 380);
        ci(c, k.g, 110, 80, 26);
      }, guide: true),
      LessonStep('Ombra propria e luce riflessa', 'Sfumare la parte in ombra a destra e in basso; lasciare un bordo più chiaro in fondo, illuminato dal piano.', (c, k) {
        final apple = curvePath([500, 330, 600, 270, 720, 320, 760, 470, 720, 640, 610, 730, 500, 715, 390, 730, 280, 640, 240, 470, 280, 320, 400, 270], close: true);
        k.radial(c, apple, const Offset(400, 420), 420, strength: 0.6, invert: true);
        k.hatch(c, apple, angle: -0.6, gap: 11, strength: 0.25);
      }),
      LessonStep('Ombra portata', 'Sul piano, l\'ombra si allunga dal lato opposto alla luce; è più scura vicino alla mela.', (c, k) {
        final sh = ovPath(640, 735, 480, 70);
        k.tone(c, sh, const Offset(520, 735), const Offset(880, 735), strength: 0.7);
      }),
    ],
  ),
  Lesson(
    id: 'tazza',
    area: 'Natura morta',
    title: 'La tazza',
    subtitle: 'Ellissi e simmetria',
    level: 'Intermedio',
    minutes: 30,
    intro: 'Gli oggetti cilindrici si costruiscono con un asse e delle ellissi. L\'ellisse in basso è più aperta di quella in alto, '
        'perché è più lontana dal livello degli occhi.',
    goals: ['Disegnare ellissi corrette sull\'asse.', 'Costruire il manico in prospettiva.', 'Ombreggiare un cilindro.'],
    tips: ['Le ellissi non hanno mai punte: anche ai lati sono arrotondate.'],
    mistakes: ['Fondo della tazza piatto: è una curva.', 'Ellissi di apertura uguale in alto e in basso.'],
    exercises: ['Disegnare un barattolo, un vaso e una bottiglia con lo stesso metodo.', 'Disegnare la tazza vista dall\'alto.'],
    steps: [
      LessonStep('Asse ed ellissi', 'Un asse verticale e due ellissi: la bocca e il fondo, più aperta.', (c, k) {
        dash(c, k.g, 450, 220, 450, 820);
        ov(c, k.g, 450, 330, 400, 100);
        ov(c, k.g, 450, 740, 320, 120);
      }, guide: true),
      LessonStep('Il corpo', 'Unire le ellissi con i fianchi che si stringono verso il fondo; il fondo segue la metà anteriore dell\'ellisse.', (c, k) {
        ov(c, k.b, 450, 330, 400, 100);
        curve(c, k.b, [250, 330, 260, 550, 290, 740]);
        curve(c, k.b, [650, 330, 640, 550, 610, 740]);
        c.drawArc(Rect.fromCenter(center: const Offset(450, 740), width: 320, height: 120), 0, math.pi, false, k.b);
        ov(c, k.t, 450, 335, 370, 82);
      }),
      LessonStep('Il manico', 'Il manico è un anello schiacciato attaccato al fianco; ha uno spessore, quindi due contorni.', (c, k) {
        curve(c, k.b, [648, 400, 760, 380, 800, 480, 760, 600, 635, 640]);
        curve(c, k.l, [646, 440, 730, 430, 750, 500, 720, 570, 640, 595]);
      }),
      LessonStep('Il chiaroscuro', 'Il cilindro si ombreggia in verticale: chiaro a sinistra, scuro a destra, con una sottile luce riflessa sul bordo.', (c, k) {
        final body = curvePath([250, 330, 260, 550, 290, 740, 450, 800, 610, 740, 640, 550, 650, 330], close: true);
        k.tone(c, body, const Offset(640, 500), const Offset(380, 500), strength: 0.6);
        k.hatch(c, polyPath([540, 340, 640, 340, 620, 760, 540, 780], close: true), angle: -1.45, gap: 9, strength: 0.4);
        k.tone(c, ovPath(450, 335, 370, 82), const Offset(300, 320), const Offset(560, 350), strength: 0.4);
        k.tone(c, ovPath(560, 800, 520, 60), const Offset(470, 800), const Offset(820, 800), strength: 0.6);
      }),
    ],
  ),
  Lesson(
    id: 'bicchiere',
    area: 'Natura morta',
    title: 'Il bicchiere di vetro',
    subtitle: 'Trasparenze e riflessi',
    level: 'Avanzato',
    minutes: 35,
    intro: 'Il vetro non ha un colore proprio: si disegna con quello che si vede attraverso e con i riflessi. '
        'Le parti più chiare e più scure sono strette e nette, e vanno lasciate o messe con decisione.',
    goals: ['Costruire il bicchiere con le ellissi.', 'Rendere la trasparenza con poche ombre nette.', 'Lasciare i riflessi bianchi.'],
    mistakes: ['Ombreggiare tutto il bicchiere: si perde la trasparenza.', 'Contorni uniformi: il vetro ha bordi chiari e scuri alternati.'],
    exercises: ['Disegnare un bicchiere mezzo pieno d\'acqua.', 'Disegnare una bottiglia davanti a un oggetto colorato.'],
    steps: [
      LessonStep('Ellissi e fianchi', 'Bocca larga, fondo più stretto e spesso.', (c, k) {
        ov(c, k.l, 500, 260, 360, 80);
        curve(c, k.l, [320, 260, 340, 520, 380, 770]);
        curve(c, k.l, [680, 260, 660, 520, 620, 770]);
        ov(c, k.l, 500, 770, 240, 64);
        ov(c, k.t, 500, 740, 230, 56);
      }),
      LessonStep('Lo spessore', 'Una seconda ellisse appena dentro la bocca e un fondo spesso con una sua ellisse interna.', (c, k) {
        ov(c, k.t, 500, 262, 340, 68);
        ov(c, k.t, 500, 715, 210, 40);
      }),
      LessonStep('Riflessi e ombre nette', 'Strisce scure verticali sui fianchi, riflessi bianchi lunghi e stretti, e il fondo più scuro.', (c, k) {
        k.hatch(c, polyPath([330, 300, 352, 300, 385, 740, 365, 740], close: true), angle: -1.5, gap: 4, strength: 0.8);
        k.hatch(c, polyPath([640, 300, 668, 300, 625, 740, 605, 740], close: true), angle: -1.5, gap: 4, strength: 0.8);
        k.tone(c, ovPath(500, 740, 230, 60), const Offset(500, 770), const Offset(500, 715), strength: 0.6);
        c.drawPath(polyPath([400, 320, 412, 320, 430, 660, 418, 660], close: true), Paint()..color = const Color(0xFFFFFFFF));
      }),
      LessonStep('Ombra e luce attraverso il vetro', 'Sul piano un\'ombra trasparente con una macchia di luce concentrata dal fondo.', (c, k) {
        k.tone(c, ovPath(640, 790, 420, 60), const Offset(520, 790), const Offset(850, 790), strength: 0.35);
        ov(c, k.t, 640, 790, 120, 28);
      }),
    ],
  ),
  Lesson(
    id: 'drappeggio',
    area: 'Natura morta',
    title: 'Il drappeggio',
    subtitle: 'Pieghe di stoffa',
    level: 'Avanzato',
    minutes: 35,
    intro: 'Le pieghe nascono dai punti in cui la stoffa è appesa o appoggiata e si irradiano da lì. '
        'Ogni piega è un piccolo cilindro: ha una cresta illuminata e un incavo in ombra.',
    goals: ['Trovare i punti di tensione.', 'Disegnare pieghe a cilindro e a zig-zag.', 'Ombreggiare creste e incavi.'],
    mistakes: ['Pieghe parallele e regolari.', 'Bordi della stoffa dritti: ondeggiano seguendo le pieghe.'],
    exercises: ['Appendere un asciugamano a un chiodo e disegnarlo.', 'Disegnare la manica di una camicia piegata al gomito.'],
    steps: [
      LessonStep('I punti di tensione', 'Due chiodi in alto: da lì la stoffa pende e forma le pieghe principali.', (c, k) {
        ci(c, k.solid, 300, 180, 10);
        ci(c, k.solid, 700, 180, 10);
        for (final d in [-120.0, -40.0, 40.0, 120.0]) {
          dash(c, k.g, 300, 180, 300 + d, 860);
          dash(c, k.g, 700, 180, 700 + d, 860);
        }
      }, guide: true),
      LessonStep('Il contorno', 'Il bordo superiore fa un festone tra i chiodi; i lati scendono e il bordo inferiore ondeggia.', (c, k) {
        curve(c, k.b, [300, 180, 400, 330, 500, 360, 600, 330, 700, 180]);
        curve(c, k.b, [300, 180, 230, 450, 180, 860]);
        curve(c, k.b, [700, 180, 770, 450, 820, 860]);
        curve(c, k.b, [180, 860, 240, 830, 300, 880, 380, 840, 460, 890, 540, 845, 620, 885, 700, 840, 760, 875, 820, 860]);
      }),
      LessonStep('Le pieghe', 'Linee che partono dai chiodi e si allargano verso il basso; il festone ha pieghe a U.', (c, k) {
        for (final x in [240.0, 300.0, 380.0, 460.0, 540.0, 620.0, 700.0, 760.0]) {
          final top = (x < 500 ? 300.0 : 700.0);
          k.taper(c, [top, 200, (top + x) / 2, 500, x, 860], 9);
        }
        for (var i = 0; i < 3; i++) {
          curve(c, k.l, [330.0 + i * 10, 220.0 + i * 30, 500, 300.0 + i * 40, 670.0 - i * 10, 220.0 + i * 30]);
        }
      }),
      LessonStep('Luci e ombre', 'Tratteggiare l\'incavo di ogni piega, lasciando chiara la cresta.', (c, k) {
        for (final x in [270.0, 340.0, 420.0, 500.0, 580.0, 660.0, 730.0]) {
          final top = (x < 500 ? 300.0 : 700.0);
          final p = polyPath([top, 200, x - 10, 860, x + 22, 860], close: true);
          k.tone(c, p, Offset(x + 10, 860), Offset(top, 220), strength: 0.55);
        }
        k.tone(c, curvePath([330, 220, 500, 300, 670, 220, 600, 330, 500, 360, 400, 330], close: true), const Offset(500, 300), const Offset(500, 360), strength: 0.5);
      }),
    ],
  ),
  Lesson(
    id: 'composizione',
    area: 'Natura morta',
    title: 'La composizione',
    subtitle: 'Mettere insieme più oggetti',
    level: 'Intermedio',
    minutes: 40,
    intro: 'Una natura morta non è un elenco di oggetti: si sceglie un punto focale, si sovrappongono le forme per creare profondità '
        'e si bilanciano masse e vuoti, ad esempio con la regola dei terzi.',
    goals: ['Usare la regola dei terzi.', 'Sovrapporre gli oggetti per dare profondità.', 'Unificare la luce.'],
    mistakes: ['Oggetti allineati come su uno scaffale.', 'Luce diversa su ogni oggetto.', 'Soggetto principale al centro esatto.'],
    exercises: ['Fare quattro schizzi in miniatura della stessa composizione con disposizioni diverse.', 'Disegnare tre oggetti di casa con una sola lampada.'],
    steps: [
      LessonStep('La griglia dei terzi', 'Dividere il foglio in tre parti per lato: i punti d\'incrocio sono i più forti.', (c, k) {
        for (final v in [333.0, 667.0]) {
          dash(c, k.g, v, 60, v, 940);
          dash(c, k.g, 60, v, 940, v);
        }
        for (final p in const [[333.0, 333.0], [667.0, 333.0], [333.0, 667.0], [667.0, 667.0]]) {
          ci(c, k.g, p[0], p[1], 12);
        }
      }, guide: true),
      LessonStep('Il piano e le sagome', 'Il tavolo sotto la metà; sagome semplici sovrapposte: una bottiglia alta, una tazza, due frutti.', (c, k) {
        ln(c, k.l, 40, 760, 960, 760);
        curve(c, k.b, [620, 220, 615, 330, 580, 400, 575, 760]);
        curve(c, k.b, [680, 220, 685, 330, 720, 400, 725, 760]);
        ov(c, k.l, 650, 220, 62, 18);
        curve(c, k.b, [330, 560, 340, 700, 360, 790]);
        curve(c, k.b, [530, 560, 520, 700, 500, 790]);
        ov(c, k.l, 430, 560, 200, 50);
        ci(c, k.b, 760, 740, 70);
        ci(c, k.b, 250, 770, 62);
      }),
      LessonStep('Sovrapposizioni', 'Gli oggetti davanti coprono quelli dietro: cancellare le linee nascoste e completare i dettagli.', (c, k) {
        curve(c, k.l, [530, 600, 580, 610, 590, 670, 525, 700]);
        k.taper(c, [760, 670, 765, 640, 780, 620], 10);
        ov(c, k.t, 430, 562, 180, 38);
      }),
      LessonStep('Una sola luce', 'Luce da sinistra per tutti gli oggetti: ombre proprie a destra e ombre portate nella stessa direzione.', (c, k) {
        k.tone(c, polyPath([650, 400, 725, 400, 725, 760, 650, 760], close: true), const Offset(725, 580), const Offset(650, 580), strength: 0.6);
        k.tone(c, polyPath([440, 560, 530, 560, 500, 790, 440, 790], close: true), const Offset(530, 680), const Offset(440, 680), strength: 0.5);
        k.radial(c, ciPath(760, 740, 70), const Offset(735, 715), 95, strength: 0.6, invert: true);
        k.radial(c, ciPath(250, 770, 62), const Offset(228, 748), 85, strength: 0.6, invert: true);
        for (final s in const [[880.0, 800.0, 220.0], [600.0, 800.0, 200.0], [360.0, 820.0, 160.0]]) {
          k.tone(c, ovPath(s[0], s[1], s[2], 36), Offset(s[0] - s[2] / 2, s[1]), Offset(s[0] + s[2] / 2, s[1]), strength: 0.55);
        }
      }),
    ],
  ),
];
