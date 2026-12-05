import 'dart:math' as math;
import 'dart:ui';

import 'lesson_core.dart';

// =============================== FONDAMENTI ===============================

final List<Lesson> kFondamenti = [
  Lesson(
    id: 'tratto',
    area: 'Fondamenti',
    title: 'Il tratto e il tratteggio',
    subtitle: 'Controllare la mano e creare i valori',
    level: 'Base',
    minutes: 20,
    intro: 'Prima di disegnare soggetti conviene allenare la mano. Il tratto deciso, il tratteggio e la sfumatura '
        'sono gli strumenti con cui si costruiscono tutte le ombre: imparare a dosarli permette di passare dal bianco '
        'al nero con tutti i grigi intermedi, cioè i «valori».',
    goals: [
      'Tracciare linee dritte e curve sicure, senza ripassare.',
      'Conoscere tratteggio parallelo, incrociato e sfumato.',
      'Costruire una scala di sette valori dal chiaro allo scuro.',
    ],
    materials: 'Matite HB, 2B e 4B; gomma pane; un foglio liscio. Nell\'app: Matita HB e Matita morbida 4B, con la pressione.',
    mistakes: [
      'Muovere solo il polso: per le linee lunghe va mosso tutto il braccio.',
      'Premere subito forte: si parte sempre leggeri e si scurisce per strati.',
      'Tratteggi disordinati: le linee di uno stesso strato vanno parallele e regolari.',
    ],
    exercises: [
      'Riempire una riga del foglio con linee orizzontali parallele, distanziate in modo uguale.',
      'Disegnare dieci cerchi di seguito con un solo gesto, senza staccare la matita.',
      'Ripetere la scala dei valori usando solo il tratteggio incrociato.',
    ],
    steps: [
      LessonStep(
        'Linee dritte e parallele',
        'Tracciare linee orizzontali, verticali e diagonali con un movimento unico e veloce, guardando il punto di arrivo e non la punta della matita. '
            'Le linee devono essere parallele e alla stessa distanza.',
        (c, k) {
          for (var i = 0; i < 6; i++) {
            ln(c, k.l, 90, 110 + i * 22.0, 420, 110 + i * 22.0);
          }
          for (var i = 0; i < 8; i++) {
            ln(c, k.l, 520 + i * 26.0, 100, 520 + i * 26.0, 230);
          }
          for (var i = 0; i < 8; i++) {
            ln(c, k.l, 760 + i * 20.0, 230, 820 + i * 20.0, 100);
          }
        },
        tip: 'Appoggiare il lato della mano sul foglio solo per i dettagli; per le linee lunghe muovere la spalla.',
      ),
      LessonStep(
        'Curve, cerchi ed ellissi',
        'Disegnare cerchi ed ellissi «girando» più volte sopra la forma con la matita leggera, poi ripassare solo il giro migliore. '
            'È il modo in cui si costruiscono teste, frutti e ruote.',
        (c, k) {
          for (var i = 0; i < 3; i++) {
            ci(c, k.g, 170 + i * 6.0, 380, 70 + i * 3.0);
          }
          ci(c, k.b, 172, 380, 72);
          ov(c, k.l, 380, 380, 190, 100);
          ov(c, k.l, 600, 380, 120, 160);
          curve(c, k.l, [720, 440, 780, 320, 850, 440, 920, 320]);
        },
      ),
      LessonStep(
        'Tratteggio parallelo',
        'Con tante linee vicine e parallele si crea un grigio. Più le linee sono fitte, più il grigio è scuro. '
            'Disegnare tre riquadri con densità crescente.',
        (c, k) {
          for (var i = 0; i < 3; i++) {
            final r = Rect.fromLTWH(90 + i * 150.0, 520, 120, 120);
            c.drawRect(r, k.t);
            k.hatch(c, Path()..addRect(r), gap: 22.0 - i * 6, angle: -0.8, width: 2.4, strength: 0.9);
          }
        },
      ),
      LessonStep(
        'Tratteggio incrociato',
        'Sovrapponendo un secondo strato di linee in un\'altra direzione il grigio diventa più scuro e uniforme. '
            'Si possono aggiungere un terzo e un quarto strato per i neri.',
        (c, k) {
          for (var i = 0; i < 3; i++) {
            final r = Rect.fromLTWH(560 + i * 140.0, 520, 110, 120);
            c.drawRect(r, k.t);
            k.hatch(c, Path()..addRect(r), gap: 16.0 - i * 3, cross: true, width: 2.2, strength: 0.9);
          }
        },
      ),
      LessonStep(
        'La scala dei valori',
        'Disegnare sette caselle e riempirle passando dal bianco della carta al nero più intenso, con salti regolari. '
            'Questa scala servirà per confrontare le ombre di ogni disegno.',
        (c, k) {
          for (var i = 0; i < 7; i++) {
            final r = Rect.fromLTWH(90 + i * 118.0, 720, 108, 108);
            c.drawRect(r, k.t);
            if (i > 0) {
              c.drawRect(r.deflate(1), Paint()..color = k.ink.withAlpha((i / 6 * 235).round()));
            }
          }
        },
        tip: 'Socchiudere gli occhi: i salti tra una casella e l\'altra devono sembrare uguali.',
      ),
      LessonStep(
        'La sfumatura',
        'Infine una striscia sfumata continua, senza linee visibili: si stende la grafite con movimenti piccoli e circolari '
            'e si alleggerisce la pressione man mano. Nell\'app si ottiene bene con la matita morbida o l\'aerografo.',
        (c, k) {
          final r = Path()..addRect(const Rect.fromLTWH(90, 870, 820, 70));
          c.drawPath(r, k.t);
          k.tone(c, r, const Offset(90, 900), const Offset(910, 900), strength: 0.95);
        },
      ),
    ],
  ),
  Lesson(
    id: 'solidi',
    area: 'Fondamenti',
    title: 'Forme e solidi',
    subtitle: 'Dal cerchio alla sfera, dal quadrato al cubo',
    level: 'Base',
    minutes: 25,
    intro: 'Quasi tutto ciò che si disegna può essere ridotto a quattro solidi: cubo, cilindro, cono e sfera. '
        'Saperli disegnare in modo convincente è il segreto per costruire teste, corpi, oggetti e animali.',
    goals: [
      'Trasformare forme piane in volumi.',
      'Disegnare le ellissi di cilindri e coni.',
      'Usare le linee nascoste per capire la struttura.',
    ],
    mistakes: [
      'Ellissi con le punte: un\'ellisse è sempre arrotondata alle estremità.',
      'Basi del cilindro piatte: la base inferiore è un\'ellisse, non una linea retta.',
      'Cubo deformato: gli spigoli verticali devono restare verticali.',
    ],
    exercises: [
      'Disegnare dieci cilindri inclinati in direzioni diverse.',
      'Disegnare un cubo visto da sotto e uno visto da sopra.',
      'Trovare cinque oggetti di casa e ridurli a solidi semplici.',
    ],
    steps: [
      LessonStep(
        'Le forme piane',
        'Disegnare un quadrato, un rettangolo, un triangolo e un cerchio. Sono la base dei quattro solidi.',
        (c, k) {
          c.drawRect(const Rect.fromLTWH(80, 120, 160, 160), k.g);
          c.drawRect(const Rect.fromLTWH(320, 110, 120, 180), k.g);
          poly(c, k.g, [560, 290, 640, 110, 720, 290], close: true);
          ci(c, k.g, 860, 200, 85);
        },
        guide: true,
      ),
      LessonStep(
        'Il cubo',
        'Dal quadrato si tirano tre linee oblique parallele e si chiude la faccia posteriore. '
            'Tratteggiando gli spigoli nascosti si capisce meglio la struttura trasparente del solido.',
        (c, k) {
          c.drawRect(const Rect.fromLTWH(80, 420, 160, 160), k.l);
          poly(c, k.l, [80, 420, 140, 370, 300, 370, 240, 420]);
          poly(c, k.l, [300, 370, 300, 530, 240, 580]);
          dash(c, k.t, 140, 370, 140, 530);
          dash(c, k.t, 140, 530, 80, 580);
          dash(c, k.t, 140, 530, 300, 530);
        },
      ),
      LessonStep(
        'Il cilindro',
        'Due ellissi uguali, una in alto e una in basso, collegate da due linee verticali tangenti. '
            'L\'ellisse in basso si vede più «aperta» perché è più lontana dalla linea degli occhi.',
        (c, k) {
          ov(c, k.l, 440, 400, 150, 46);
          ov(c, k.g, 440, 590, 150, 60);
          ln(c, k.l, 365, 400, 365, 590);
          ln(c, k.l, 515, 400, 515, 590);
          c.drawArc(Rect.fromCenter(center: const Offset(440, 590), width: 150, height: 60), 0, math.pi, false, k.l);
        },
      ),
      LessonStep(
        'Il cono',
        'Un\'ellisse alla base e due linee che salgono fino al vertice, tangenti ai bordi dell\'ellisse.',
        (c, k) {
          ov(c, k.g, 660, 590, 170, 56);
          c.drawArc(Rect.fromCenter(center: const Offset(660, 590), width: 170, height: 56), 0, math.pi, false, k.l);
          ln(c, k.l, 576, 588, 660, 380);
          ln(c, k.l, 744, 588, 660, 380);
        },
      ),
      LessonStep(
        'La sfera',
        'Un cerchio diventa sfera con le linee di contorno curve (come meridiani e equatore) e, soprattutto, con l\'ombra.',
        (c, k) {
          ci(c, k.l, 870, 490, 95);
          c.drawArc(Rect.fromCenter(center: const Offset(870, 490), width: 190, height: 60), 0, math.pi, false, k.g);
          c.drawArc(Rect.fromCenter(center: const Offset(870, 490), width: 70, height: 190), -math.pi / 2, math.pi, false, k.g);
        },
      ),
      LessonStep(
        'Il volume con le ombre',
        'Con una luce che arriva da sinistra in alto, le facce rivolte a destra si scuriscono. '
            'Tratteggiare le facce in ombra e aggiungere le ombre portate a terra.',
        (c, k) {
          k.hatch(c, polyPath([240, 420, 300, 370, 300, 530, 240, 580], close: true), gap: 9);
          k.hatch(c, polyPath([470, 400, 515, 400, 515, 590, 470, 618], close: true), gap: 9);
          k.hatch(c, polyPath([660, 380, 744, 588, 690, 616], close: true), gap: 9);
          final sphere = ciPath(870, 490, 95);
          k.tone(c, sphere, const Offset(960, 560), const Offset(820, 430), strength: 0.75);
          k.tone(c, ovPath(310, 600, 200, 34), const Offset(240, 600), const Offset(410, 600), strength: 0.5);
          k.tone(c, ovPath(920, 600, 190, 30), const Offset(860, 600), const Offset(1000, 600), strength: 0.5);
        },
      ),
    ],
  ),
  Lesson(
    id: 'luce',
    area: 'Fondamenti',
    title: 'Luce e ombra',
    subtitle: 'Il chiaroscuro sulla sfera',
    level: 'Base',
    minutes: 30,
    intro: 'Il chiaroscuro dà profondità a qualsiasi disegno. Su una sfera illuminata si riconoscono sempre le stesse zone: '
        'luce, punto luce, mezzatinta, linea d\'ombra (terminatore), ombra propria, luce riflessa e ombra portata. '
        'Imparate qui, si ritrovano su volti, frutti e panneggi.',
    goals: [
      'Riconoscere le sette zone di luce e ombra.',
      'Posizionare l\'ombra portata in base alla luce.',
      'Sfumare in modo graduale.',
    ],
    mistakes: [
      'Ombra uniforme e piatta: l\'ombra propria ha sempre una luce riflessa sul bordo.',
      'Contorno scuro tutto intorno: la parte illuminata della sfera ha un bordo leggero.',
      'Ombra portata sbagliata: è opposta alla fonte di luce ed è più scura vicino all\'oggetto.',
    ],
    exercises: [
      'Disegnare la stessa sfera con la luce da destra, dall\'alto e da dietro.',
      'Illuminare una mela con una lampada e riconoscere le sette zone dal vero.',
    ],
    steps: [
      LessonStep(
        'Sfera e direzione della luce',
        'Disegnare un cerchio e decidere da dove arriva la luce: qui da sinistra in alto. Una freccia aiuta a ricordarlo.',
        (c, k) {
          ci(c, k.l, 520, 470, 220);
          ln(c, k.g, 520, 860, 980, 860);
          ln(c, k.l, 110, 110, 230, 200);
          poly(c, k.l, [205, 165, 230, 200, 188, 200]);
          ci(c, k.l, 95, 95, 26);
        },
      ),
      LessonStep(
        'La linea d\'ombra',
        'La linea che separa la parte illuminata da quella in ombra (il terminatore) è un arco ellittico, perpendicolare alla direzione della luce.',
        (c, k) {
          c.save();
          c.translate(520, 470);
          c.rotate(-0.85);
          c.drawArc(Rect.fromCenter(center: const Offset(40, 0), width: 150, height: 440), -math.pi / 2, math.pi, false, k.g);
          c.restore();
        },
        guide: true,
      ),
      LessonStep(
        'L\'ombra propria',
        'Scurire tutta la zona oltre il terminatore con un tratteggio regolare. Il punto più scuro è subito dopo la linea d\'ombra, non sul bordo.',
        (c, k) {
          final shadow = Path.combine(
            PathOperation.difference,
            ciPath(520, 470, 220),
            ciPath(470, 420, 215),
          );
          k.hatch(c, shadow, gap: 9, cross: true, width: 2, strength: 0.8);
        },
      ),
      LessonStep(
        'Mezzatinta e luce',
        'Tra la luce e l\'ombra c\'è una zona di passaggio, la mezzatinta: si sfuma in modo graduale. '
            'Il punto luce, il riflesso più chiaro, resta bianco.',
        (c, k) {
          final s = ciPath(520, 470, 220);
          k.tone(c, s, const Offset(700, 650), const Offset(420, 360), strength: 0.7);
          ci(c, k.g, 440, 380, 34);
        },
      ),
      LessonStep(
        'Luce riflessa e ombra portata',
        'Sul bordo in ombra la sfera riceve un po\' di luce rimbalzata dal piano: si schiarisce con la gomma. '
            'A terra, dalla parte opposta alla luce, si disegna l\'ombra portata: più scura e netta vicino alla sfera, più sfumata lontano.',
        (c, k) {
          final cast = ovPath(690, 700, 470, 110);
          k.tone(c, cast, const Offset(560, 700), const Offset(930, 720), strength: 0.85);
          k.hatch(c, cast, gap: 10, width: 2, strength: 0.5);
          c.drawArc(Rect.fromCircle(center: const Offset(520, 470), radius: 205), 0.1, 1.4, false, k.g);
        },
      ),
    ],
  ),
  Lesson(
    id: 'prospettiva1',
    area: 'Fondamenti',
    title: 'Prospettiva a un punto di fuga',
    subtitle: 'Strade, corridoi e stanze',
    level: 'Intermedio',
    minutes: 30,
    intro: 'Nella prospettiva centrale le linee che si allontanano da chi guarda convergono tutte in un unico punto sull\'orizzonte. '
        'È perfetta per strade, binari, corridoi e interni visti di fronte.',
    goals: [
      'Fissare orizzonte e punto di fuga.',
      'Disegnare solidi e ambienti in profondità.',
      'Capire perché gli oggetti lontani diventano piccoli.',
    ],
    mistakes: [
      'Linee orizzontali che convergono: in questa prospettiva le linee frontali restano orizzontali.',
      'Punto di fuga fuori dall\'orizzonte: deve stare sempre sulla linea dell\'orizzonte.',
    ],
    exercises: [
      'Disegnare una fila di pali della luce lungo una strada, sempre più piccoli.',
      'Disegnare una stanza vista dalla porta, con finestra e tavolo.',
    ],
    steps: [
      LessonStep(
        'Orizzonte e punto di fuga',
        'Tracciare l\'orizzonte (all\'altezza degli occhi) e segnare su di esso il punto di fuga.',
        (c, k) {
          ln(c, k.g, 40, 420, 960, 420);
          ci(c, k.solid, 500, 420, 8);
        },
        guide: true,
      ),
      LessonStep(
        'Le facce frontali',
        'Disegnare alcuni rettangoli frontali: un parallelepipedo sotto l\'orizzonte (lo si vede da sopra) e uno sopra (lo si vede da sotto).',
        (c, k) {
          c.drawRect(const Rect.fromLTWH(120, 580, 200, 140), k.l);
          c.drawRect(const Rect.fromLTWH(660, 160, 200, 130), k.l);
        },
      ),
      LessonStep(
        'Le linee di fuga',
        'Dagli angoli dei rettangoli tirare linee leggere verso il punto di fuga.',
        (c, k) {
          for (final p in const [[120.0, 580.0], [320.0, 580.0], [320.0, 720.0], [660.0, 290.0], [860.0, 290.0], [860.0, 160.0]]) {
            dash(c, k.g, p[0], p[1], 500, 420);
          }
        },
        guide: true,
      ),
      LessonStep(
        'Chiudere i solidi',
        'Scegliere la profondità e chiudere le facce posteriori con linee parallele a quelle frontali.',
        (c, k) {
          poly(c, k.l, [120, 580, 230, 520, 360, 520, 320, 580]);
          ln(c, k.l, 360, 520, 360, 610);
          ln(c, k.l, 360, 610, 320, 720);
          poly(c, k.l, [660, 290, 600, 340, 760, 340, 860, 290]);
          ln(c, k.l, 760, 340, 760, 330);
        },
      ),
      LessonStep(
        'La strada',
        'Due linee che partono dal basso e arrivano al punto di fuga formano una strada. I pali lungo il bordo si rimpiccioliscono seguendo le stesse linee.',
        (c, k) {
          ln(c, k.l, 380, 1000, 495, 425);
          ln(c, k.l, 620, 1000, 505, 425);
          for (var i = 0; i < 5; i++) {
            final t = 1 - i * 0.2;
            final x = 500 + 230 * t, yb = 420 + 520 * t, h = 360 * t;
            ln(c, k.t, x, yb, x, yb - h);
          }
          dash(c, k.g, 730, 940, 500, 420);
          dash(c, k.g, 730, 580, 500, 420);
        },
      ),
    ],
  ),
  Lesson(
    id: 'prospettiva2',
    area: 'Fondamenti',
    title: 'Prospettiva a due punti di fuga',
    subtitle: 'Una casa vista di spigolo',
    level: 'Intermedio',
    minutes: 35,
    intro: 'Quando un oggetto si vede di spigolo, le sue facce fuggono verso due punti diversi sull\'orizzonte. '
        'È la prospettiva più usata per edifici e oggetti di tutti i giorni.',
    goals: [
      'Disegnare un parallelepipedo visto di spigolo.',
      'Costruire tetto, porta e finestre in prospettiva.',
    ],
    mistakes: [
      'Punti di fuga troppo vicini: deformano l\'oggetto; meglio metterli lontani, anche fuori dal foglio.',
      'Linee verticali inclinate: in questa prospettiva le verticali restano verticali.',
    ],
    exercises: [
      'Disegnare tre scatole: una sopra, una sotto e una attraversata dall\'orizzonte.',
      'Disegnare un angolo di strada con due edifici.',
    ],
    steps: [
      LessonStep(
        'Orizzonte e due punti',
        'Tracciare l\'orizzonte e due punti di fuga ai lati, il più lontano possibile.',
        (c, k) {
          ln(c, k.g, 20, 380, 980, 380);
          ci(c, k.solid, 40, 380, 8);
          ci(c, k.solid, 960, 380, 8);
        },
        guide: true,
      ),
      LessonStep(
        'Lo spigolo',
        'Disegnare lo spigolo verticale più vicino: è la linea più lunga dell\'edificio.',
        (c, k) {
          ln(c, k.b, 470, 300, 470, 760);
        },
      ),
      LessonStep(
        'Le facce',
        'Dalle estremità dello spigolo tirare linee verso i due punti di fuga e chiudere le due facce con altri due spigoli verticali.',
        (c, k) {
          dash(c, k.g, 470, 300, 40, 380);
          dash(c, k.g, 470, 760, 40, 380);
          dash(c, k.g, 470, 300, 960, 380);
          dash(c, k.g, 470, 760, 960, 380);
          ln(c, k.l, 470, 300, 200, 350);
          ln(c, k.l, 470, 760, 200, 620);
          ln(c, k.l, 200, 350, 200, 620);
          ln(c, k.l, 470, 300, 800, 360);
          ln(c, k.l, 470, 760, 800, 640);
          ln(c, k.l, 800, 360, 800, 640);
        },
      ),
      LessonStep(
        'Il tetto',
        'Trovare il centro della facciata sinistra incrociando le diagonali; da lì salire per il colmo. '
            'La linea di colmo fugge verso il punto di destra.',
        (c, k) {
          dash(c, k.g, 200, 350, 470, 760);
          dash(c, k.g, 470, 300, 200, 620);
          poly(c, k.l, [200, 350, 330, 180, 470, 300]);
          ln(c, k.l, 330, 180, 650, 250);
          ln(c, k.l, 650, 250, 800, 360);
        },
      ),
      LessonStep(
        'Porta, finestre e ombra',
        'Porte e finestre seguono le stesse linee di fuga della loro facciata. Tratteggiare la facciata in ombra.',
        (c, k) {
          poly(c, k.l, [560, 520, 640, 538, 640, 690, 560, 715], close: true);
          poly(c, k.l, [250, 420, 330, 405, 330, 480, 250, 492], close: true);
          poly(c, k.l, [360, 400, 430, 388, 430, 460, 360, 470], close: true);
          poly(c, k.l, [690, 420, 760, 432, 760, 510, 690, 500], close: true);
          k.hatch(c, polyPath([470, 300, 800, 360, 800, 640, 470, 760], close: true), gap: 11, strength: 0.6);
        },
      ),
    ],
  ),
  Lesson(
    id: 'misure',
    area: 'Fondamenti',
    title: 'Misurare e comporre',
    subtitle: 'Proporzioni, spazi negativi e regola dei terzi',
    level: 'Intermedio',
    minutes: 25,
    intro: 'Disegnare dal vero richiede di misurare: si sceglie un\'unità (per esempio la larghezza di un vaso) '
        'e si confronta tutto con quella. Poi si decide dove mettere il soggetto nel foglio, cioè la composizione.',
    goals: [
      'Usare un\'unità di misura per controllare le proporzioni.',
      'Vedere gli spazi negativi tra le forme.',
      'Comporre con la regola dei terzi.',
    ],
    mistakes: [
      'Disegnare ciò che «si sa» invece di ciò che si vede: misurare sempre.',
      'Soggetto piccolo al centro del foglio: occupare lo spazio con decisione.',
    ],
    exercises: [
      'Misurare una bottiglia: quante larghezze sta in altezza?',
      'Disegnare solo lo spazio vuoto tra le gambe di una sedia.',
    ],
    steps: [
      LessonStep(
        'La griglia dei terzi',
        'Dividere il foglio in tre parti in orizzontale e in verticale. I quattro incroci sono i punti più forti dove collocare il soggetto.',
        (c, k) {
          c.drawRect(const Rect.fromLTWH(60, 60, 880, 880), k.g);
          for (final v in [353.0, 647.0]) {
            dash(c, k.g, v, 60, v, 940);
            dash(c, k.g, 60, v, 940, v);
          }
          for (final p in const [[353.0, 353.0], [647.0, 353.0], [353.0, 647.0], [647.0, 647.0]]) {
            ci(c, k.g, p[0], p[1], 12);
          }
        },
        guide: true,
      ),
      LessonStep(
        'L\'unità di misura',
        'Il vaso è largo un\'unità: segnare quante unità è alto (qui tre) con piccole tacche. Ogni parte si confronta con l\'unità.',
        (c, k) {
          for (var i = 0; i <= 3; i++) {
            ln(c, k.t, 820, 220 + i * 160.0, 860, 220 + i * 160.0);
          }
          ln(c, k.t, 840, 220, 840, 700);
          ln(c, k.t, 560, 180, 720, 180);
          ln(c, k.t, 560, 170, 560, 190);
          ln(c, k.t, 720, 170, 720, 190);
        },
      ),
      LessonStep(
        'La sagoma del vaso',
        'Con l\'asse centrale e le misure, disegnare la sagoma simmetrica: collo stretto, spalla larga, piede.',
        (c, k) {
          dash(c, k.g, 640, 200, 640, 720);
          curve(c, k.b, [600, 220, 605, 300, 560, 380, 545, 520, 580, 650, 600, 700]);
          curve(c, k.b, [680, 220, 675, 300, 720, 380, 735, 520, 700, 650, 680, 700]);
          ov(c, k.l, 640, 220, 80, 18);
          ln(c, k.l, 590, 700, 690, 700);
        },
      ),
      LessonStep(
        'Gli spazi negativi',
        'Osservare la forma dello spazio vuoto intorno al soggetto: aiuta a correggere le curve. Accanto al vaso, una mela completa la composizione.',
        (c, k) {
          curve(c, k.b, [380, 600, 330, 590, 300, 640, 320, 700, 380, 712, 440, 700, 460, 640, 430, 590, 380, 600]);
          curve(c, k.l, [380, 600, 385, 570, 400, 555]);
          ln(c, k.l, 100, 712, 900, 712);
        },
      ),
      LessonStep(
        'Volume e ombre',
        'Con la luce da sinistra, scurire il lato destro di vaso e mela e disegnare le ombre portate sul piano.',
        (c, k) {
          final vase = curvePath([640, 225, 675, 300, 720, 380, 735, 520, 700, 650, 680, 700, 640, 700], close: true);
          k.tone(c, vase, const Offset(735, 500), const Offset(640, 500), strength: 0.7);
          final apple = curvePath([400, 600, 440, 600, 460, 640, 440, 700, 400, 712], close: true);
          k.tone(c, apple, const Offset(460, 650), const Offset(390, 650), strength: 0.7);
          k.tone(c, ovPath(820, 712, 240, 30), const Offset(700, 712), const Offset(940, 712), strength: 0.6);
          k.tone(c, ovPath(500, 714, 130, 22), const Offset(440, 714), const Offset(565, 714), strength: 0.6);
        },
      ),
    ],
  ),
];
