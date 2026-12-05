import 'dart:math' as math;
import 'dart:ui';

/// Corso di disegno: lezioni a passi, ognuna con testo guida e disegno di
/// esempio. Ogni passo disegna solo le linee nuove, in uno spazio 1000×1000.

typedef StepPainter = void Function(Canvas c, Paint p);

class LessonStep {
  final String title;
  final String text;
  final StepPainter draw;
  const LessonStep(this.title, this.text, this.draw);
}

class Lesson {
  final String id;
  final String area; // 'Ritratto' o 'Natura'
  final String title;
  final String subtitle;
  final String intro;
  final List<String> tips;
  final List<LessonStep> steps;
  const Lesson({
    required this.id,
    required this.area,
    required this.title,
    required this.subtitle,
    required this.intro,
    required this.tips,
    required this.steps,
  });
}

const List<String> kLessonAreas = ['Ritratto', 'Natura'];

// ---------------------------------------------------------------------------
// Aiuti per disegnare

void _l(Canvas c, Paint p, double x1, double y1, double x2, double y2) => c.drawLine(Offset(x1, y1), Offset(x2, y2), p);

void _ov(Canvas c, Paint p, double cx, double cy, double w, double h) =>
    c.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: w, height: h), p);

void _ci(Canvas c, Paint p, double cx, double cy, double r) => c.drawCircle(Offset(cx, cy), r, p);

/// Linea tratteggiata (per le linee guida).
void _dash(Canvas c, Paint p, double x1, double y1, double x2, double y2, {double dash = 18, double gap = 12}) {
  final dx = x2 - x1, dy = y2 - y1;
  final len = math.sqrt(dx * dx + dy * dy);
  if (len == 0) return;
  final ux = dx / len, uy = dy / len;
  var d = 0.0;
  while (d < len) {
    final e = math.min(d + dash, len);
    c.drawLine(Offset(x1 + ux * d, y1 + uy * d), Offset(x1 + ux * e, y1 + uy * e), p);
    d = e + gap;
  }
}

Path _pts(List<double> xy, {bool close = false, bool smooth = false}) {
  final path = Path()..moveTo(xy[0], xy[1]);
  if (!smooth) {
    for (var i = 2; i < xy.length; i += 2) {
      path.lineTo(xy[i], xy[i + 1]);
    }
  } else {
    // curva morbida che passa per i punti (Catmull-Rom → Bézier)
    final n = xy.length ~/ 2;
    Offset pt(int i) {
      final k = math.max(0, math.min(n - 1, i));
      return Offset(xy[k * 2], xy[k * 2 + 1]);
    }
    for (var i = 0; i < n - 1; i++) {
      final p0 = pt(i - 1), p1 = pt(i), p2 = pt(i + 1), p3 = pt(i + 2);
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
  }
  if (close) path.close();
  return path;
}

void _curve(Canvas c, Paint p, List<double> xy, {bool close = false}) => c.drawPath(_pts(xy, smooth: true, close: close), p);

void _poly(Canvas c, Paint p, List<double> xy, {bool close = false}) => c.drawPath(_pts(xy, close: close), p);

/// Occhio a mandorla (frontale) centrato in cx, cy.
void _eye(Canvas c, Paint p, double cx, double cy, double w, {bool iris = true}) {
  final h = w * 0.42;
  final path = Path()
    ..moveTo(cx - w / 2, cy)
    ..quadraticBezierTo(cx - w * 0.05, cy - h, cx + w / 2, cy - h * 0.1)
    ..quadraticBezierTo(cx + w * 0.05, cy + h * 0.75, cx - w / 2, cy);
  c.drawPath(path, p);
  if (iris) {
    c.save();
    c.clipPath(path);
    _ci(c, p, cx + w * 0.02, cy - h * 0.12, w * 0.22);
    c.restore();
  }
}

Path _petal(Offset a, Offset b, double width) {
  final mid = Offset.lerp(a, b, 0.5)!;
  final d = b - a;
  final l = d.distance;
  final n = Offset(-d.dy / l, d.dx / l) * width;
  return Path()
    ..moveTo(a.dx, a.dy)
    ..quadraticBezierTo(mid.dx + n.dx, mid.dy + n.dy, b.dx, b.dy)
    ..quadraticBezierTo(mid.dx - n.dx, mid.dy - n.dy, a.dx, a.dy)
    ..close();
}

Offset _pol(double cx, double cy, double r, double a) => Offset(cx + math.cos(a) * r, cy + math.sin(a) * r);

// ---------------------------------------------------------------------------
// Lezioni

final List<Lesson> kLessons = [
  // =========================== RITRATTO ===========================
  Lesson(
    id: 'viso',
    area: 'Ritratto',
    title: 'Il viso di fronte',
    subtitle: 'Proporzioni e linee guida',
    intro: 'Un volto credibile nasce dalle proporzioni, non dai dettagli. In questa lezione si costruisce '
        'la testa con poche linee guida, poi si collocano occhi, naso, bocca e orecchie nelle posizioni giuste.',
    tips: [
      'Tenere la matita leggera nelle prime fasi: le linee guida si cancellano o si coprono dopo.',
      'Gli occhi stanno a metà altezza della testa, non in alto come spesso si crede.',
      'Controllare le distanze confrontandole tra loro, non a occhio libero.',
    ],
    steps: [
      LessonStep(
        'La forma della testa',
        'Disegnare un ovale leggermente più stretto in basso, come un uovo capovolto. '
            'L\'altezza è circa una volta e mezza la larghezza. Non serve che sia perfetto: è una forma di partenza.',
        (c, p) {
          final path = Path()
            ..moveTo(500, 160)
            ..cubicTo(650, 160, 725, 280, 722, 440)
            ..cubicTo(720, 600, 640, 740, 500, 770)
            ..cubicTo(360, 740, 280, 600, 278, 440)
            ..cubicTo(275, 280, 350, 160, 500, 160)
            ..close();
          c.drawPath(path, p);
        },
      ),
      LessonStep(
        'Asse e linea degli occhi',
        'Tracciare una linea verticale al centro: divide il volto in due metà simmetriche. '
            'Poi una linea orizzontale esattamente a metà altezza della testa: è la linea degli occhi.',
        (c, p) {
          _dash(c, p, 500, 140, 500, 790);
          _dash(c, p, 270, 460, 730, 460);
        },
      ),
      LessonStep(
        'Attaccatura, sopracciglia, naso, bocca',
        'Dividere lo spazio tra la linea degli occhi e il mento: a metà cade la base del naso. '
            'La bocca sta a circa un terzo della distanza tra naso e mento. '
            'Sopra, l\'attaccatura dei capelli divide in tre parti uguali la fronte con le sopracciglia e il naso.',
        (c, p) {
          _dash(c, p, 300, 255, 700, 255, dash: 10, gap: 10);
          _dash(c, p, 320, 415, 680, 415, dash: 10, gap: 10);
          _dash(c, p, 380, 600, 620, 600, dash: 10, gap: 10);
          _dash(c, p, 400, 658, 600, 658, dash: 10, gap: 10);
        },
      ),
      LessonStep(
        'Gli occhi',
        'La larghezza della testa sulla linea degli occhi corrisponde a circa cinque occhi. '
            'Tra i due occhi c\'è lo spazio di un occhio. Disegnare due mandorle con l\'angolo interno '
            'più basso e arrotondato, e accennare l\'iride sotto la palpebra superiore.',
        (c, p) {
          _eye(c, p, 412, 462, 92);
          final path = Path()
            ..moveTo(632, 462)
            ..quadraticBezierTo(592, 423, 543, 458)
            ..quadraticBezierTo(588, 495, 632, 462);
          c.drawPath(path, p);
          c.save();
          c.clipPath(path);
          _ci(c, p, 586, 457, 20);
          c.restore();
          _curve(c, p, [350, 412, 400, 398, 455, 408]);
          _curve(c, p, [545, 408, 600, 398, 650, 412]);
        },
      ),
      LessonStep(
        'Il naso',
        'La base del naso è larga quanto la distanza tra gli angoli interni degli occhi. '
            'Disegnare la punta come una piccola curva centrale, le due narici ai lati e due ali morbide. '
            'Il dorso si suggerisce appena, con una sola linea leggera.',
        (c, p) {
          _curve(c, p, [478, 585, 500, 600, 522, 585]);
          _curve(c, p, [455, 575, 448, 598, 470, 605]);
          _curve(c, p, [545, 575, 552, 598, 530, 605]);
          _curve(c, p, [482, 470, 478, 530, 470, 565]);
        },
      ),
      LessonStep(
        'La bocca',
        'Gli angoli della bocca cadono più o meno sotto le pupille. Disegnare prima la linea tra le labbra, '
            'con una leggera onda al centro; poi l\'arco di Cupido del labbro superiore e la curva più piena di quello inferiore.',
        (c, p) {
          _curve(c, p, [420, 660, 470, 655, 500, 662, 530, 655, 580, 660]);
          _curve(c, p, [428, 658, 470, 635, 492, 640, 500, 645, 508, 640, 530, 635, 572, 658]);
          _curve(c, p, [440, 668, 500, 700, 560, 668]);
        },
      ),
      LessonStep(
        'Orecchie, capelli e collo',
        'Le orecchie si trovano tra la linea delle sopracciglia e la base del naso. '
            'I capelli hanno volume: partono dall\'attaccatura ma si allargano oltre il contorno del cranio. '
            'Il collo scende dai lati della mascella ed è largo quasi quanto il viso.',
        (c, p) {
          _curve(c, p, [280, 420, 250, 430, 245, 500, 265, 570, 290, 595]);
          _curve(c, p, [720, 420, 750, 430, 755, 500, 735, 570, 710, 595]);
          _curve(c, p, [272, 430, 260, 300, 330, 190, 500, 150, 670, 190, 740, 300, 728, 430]);
          _curve(c, p, [300, 330, 380, 250, 500, 255, 620, 250, 700, 330]);
          _curve(c, p, [395, 735, 392, 820, 380, 880]);
          _curve(c, p, [605, 735, 608, 820, 620, 880]);
        },
      ),
    ],
  ),
  Lesson(
    id: 'occhi',
    area: 'Ritratto',
    title: 'Gli occhi',
    subtitle: 'Palpebre, iride, ciglia, sopracciglio',
    intro: 'L\'occhio è una sfera coperta in parte dalle palpebre. Pensarlo così aiuta a disegnare '
        'curve corrette e a non farlo sembrare piatto.',
    tips: [
      'L\'iride non è mai un cerchio intero: la palpebra superiore ne copre sempre una parte.',
      'Il riflesso di luce va nella stessa posizione in entrambi gli occhi.',
      'Le ciglia crescono a ciuffi e curvano verso l\'esterno; non disegnarle tutte uguali.',
    ],
    steps: [
      LessonStep(
        'La forma a mandorla',
        'Disegnare la palpebra superiore come un arco più alto verso l\'interno, e quella inferiore come un arco '
            'più basso e piatto. L\'angolo interno (verso il naso) è più basso e arrotondato, quello esterno più appuntito.',
        (c, p) {
          _dash(c, p, 180, 500, 820, 500);
          final eye = Path()
            ..moveTo(230, 520)
            ..cubicTo(330, 360, 620, 330, 780, 490)
            ..cubicTo(640, 620, 380, 640, 230, 520);
          c.drawPath(eye, p);
        },
      ),
      LessonStep(
        'Iride e pupilla',
        'Il centro dell\'iride è un po\' sopra la metà dell\'occhio. Disegnare un cerchio grande che venga tagliato '
            'dalla palpebra superiore, poi la pupilla al centro.',
        (c, p) {
          final eye = Path()
            ..moveTo(230, 520)
            ..cubicTo(330, 360, 620, 330, 780, 490)
            ..cubicTo(640, 620, 380, 640, 230, 520);
          c.save();
          c.clipPath(eye);
          _ci(c, p, 505, 470, 120);
          c.restore();
          _ci(c, p, 505, 470, 48);
        },
      ),
      LessonStep(
        'Il riflesso di luce',
        'Aggiungere un piccolo cerchio di luce sul bordo tra pupilla e iride, dalla parte della sorgente luminosa. '
            'Quel puntino bianco va lasciato senza colore: è ciò che rende l\'occhio vivo.',
        (c, p) {
          _ci(c, p, 545, 432, 20);
        },
      ),
      LessonStep(
        'La piega della palpebra',
        'Sopra l\'occhio, seguire con una seconda curva la forma della palpebra superiore: è la piega che separa '
            'la palpebra dall\'arcata. Sotto, una linea leggera indica lo spessore della palpebra inferiore.',
        (c, p) {
          _curve(c, p, [260, 470, 380, 335, 560, 305, 760, 430]);
          _curve(c, p, [300, 560, 450, 620, 650, 580]);
        },
      ),
      LessonStep(
        'Le ciglia',
        'Partire dal bordo della palpebra superiore con trattini curvi, più lunghi e fitti verso l\'esterno. '
            'Le ciglia inferiori sono più corte e rade.',
        (c, p) {
          for (var i = 0; i <= 10; i++) {
            final t = i / 10;
            final x = 300 + t * 470;
            final y = 440 - math.sin(t * math.pi) * 80 + t * 40;
            final len = 30 + t * 45;
            _curve(c, p, [x, y, x + 8 + t * 20, y - len * 0.6, x + 20 + t * 40, y - len]);
          }
          for (var i = 0; i <= 6; i++) {
            final t = i / 6;
            final x = 420 + t * 330;
            final y = 595 - math.sin(t * math.pi) * 15 - t * 70;
            _l(c, p, x, y, x + 10, y + 20);
          }
        },
      ),
      LessonStep(
        'Il sopracciglio',
        'Il sopracciglio segue l\'osso dell\'arcata: parte più spesso sopra l\'angolo interno, sale fino a circa '
            'due terzi e scende assottigliandosi verso l\'esterno.',
        (c, p) {
          final b = Path()
            ..moveTo(220, 300)
            ..cubicTo(300, 240, 520, 190, 640, 205)
            ..cubicTo(720, 215, 790, 260, 820, 300)
            ..cubicTo(760, 270, 690, 245, 620, 240)
            ..cubicTo(500, 235, 330, 270, 230, 325)
            ..close();
          c.drawPath(b, p);
        },
      ),
    ],
  ),
  Lesson(
    id: 'naso',
    area: 'Ritratto',
    title: 'Il naso',
    subtitle: 'Dorso, punta, ali e narici',
    intro: 'Il naso si costruisce con tre volumi: la punta come una sfera e le due ali come sfere più piccole ai lati. '
        'Il dorso collega la punta alla fronte.',
    tips: [
      'Evitare di contornare tutto il naso: basta suggerire punta, narici e un lato del dorso.',
      'Le narici sono forme scure ma morbide, non due puntini neri.',
    ],
    steps: [
      LessonStep(
        'Il dorso',
        'Disegnare due linee leggere che scendono dalla zona tra gli occhi e si allargano un poco verso il basso.',
        (c, p) {
          _dash(c, p, 455, 180, 420, 620);
          _dash(c, p, 545, 180, 580, 620);
        },
      ),
      LessonStep(
        'Punta e ali',
        'Disegnare un cerchio per la punta e due cerchi più piccoli ai lati, leggermente più in basso: sono le ali del naso.',
        (c, p) {
          _ci(c, p, 500, 640, 72);
          _ci(c, p, 395, 675, 50);
          _ci(c, p, 605, 675, 50);
        },
      ),
      LessonStep(
        'Le narici',
        'Sotto la punta, tra punta e ali, disegnare due forme a virgola rivolte verso il centro.',
        (c, p) {
          _curve(c, p, [430, 705, 455, 690, 478, 708, 460, 722, 430, 715], close: true);
          _curve(c, p, [570, 705, 545, 690, 522, 708, 540, 722, 570, 715], close: true);
        },
      ),
      LessonStep(
        'Il contorno finale',
        'Ripassare solo le linee utili: il profilo della punta, le ali e un lato del dorso. '
            'Le altre linee guida si lasciano chiare o si cancellano.',
        (c, p) {
          _curve(c, p, [350, 700, 345, 650, 380, 625, 430, 640]);
          _curve(c, p, [650, 700, 655, 650, 620, 625, 570, 640]);
          _curve(c, p, [440, 690, 500, 720, 560, 690]);
          _curve(c, p, [540, 250, 548, 400, 565, 560]);
        },
      ),
    ],
  ),
  Lesson(
    id: 'bocca',
    area: 'Ritratto',
    title: 'La bocca',
    subtitle: 'Labbra e arco di Cupido',
    intro: 'Le labbra poggiano sulla curva dei denti, quindi non sono piatte: la linea centrale è leggermente arcuata.',
    tips: [
      'La linea tra le labbra è la più scura; il contorno esterno va tenuto leggero.',
      'Il labbro superiore di solito è più sottile e più in ombra di quello inferiore.',
    ],
    steps: [
      LessonStep(
        'Linea centrale e asse',
        'Disegnare la linea tra le labbra con un piccolo avvallamento al centro, e un asse verticale leggero per la simmetria.',
        (c, p) {
          _dash(c, p, 500, 330, 500, 720);
          _curve(c, p, [280, 520, 380, 510, 460, 515, 500, 528, 540, 515, 620, 510, 720, 520]);
        },
      ),
      LessonStep(
        'Il labbro superiore',
        'Dagli angoli salire verso il centro formando le due punte dell\'arco di Cupido, con una piccola valle al centro.',
        (c, p) {
          _poly(c, p, [285, 518, 440, 448, 500, 470, 560, 448, 715, 518]);
        },
      ),
      LessonStep(
        'Il labbro inferiore',
        'Disegnare una curva più ampia e piena, che parte poco dentro gli angoli e scende al centro.',
        (c, p) {
          _curve(c, p, [310, 528, 400, 620, 500, 645, 600, 620, 690, 528]);
        },
      ),
      LessonStep(
        'Dettagli e volumi',
        'Accennare il solco tra naso e labbro (filtro) con due brevi linee, le pieghe agli angoli '
            'e l\'ombra sotto il labbro inferiore.',
        (c, p) {
          _l(c, p, 470, 360, 465, 455);
          _l(c, p, 530, 360, 535, 455);
          _curve(c, p, [270, 505, 262, 520, 275, 538]);
          _curve(c, p, [730, 505, 738, 520, 725, 538]);
          _curve(c, p, [420, 690, 500, 700, 580, 690]);
        },
      ),
    ],
  ),
  Lesson(
    id: 'corpo',
    area: 'Ritratto',
    title: 'Il corpo umano',
    subtitle: 'Le proporzioni a 8 teste',
    intro: 'Nella figura adulta idealizzata l\'altezza è circa otto volte la testa. '
        'Si usa questa misura per collocare spalle, vita, fianchi, ginocchia e piedi.',
    tips: [
      'Disegnare prima lo schema (manichino) e solo dopo il contorno.',
      'Le articolazioni sono cerchi: aiutano a piegare braccia e gambe in modo naturale.',
      'Le braccia distese arrivano a metà coscia.',
    ],
    steps: [
      LessonStep(
        'Le otto misure',
        'Tracciare un asse verticale e dividerlo in otto parti uguali: ognuna è alta quanto la testa.',
        (c, p) {
          _l(c, p, 500, 50, 500, 950);
          for (var i = 0; i <= 8; i++) {
            _l(c, p, 470, 50 + i * 112.5, 530, 50 + i * 112.5);
          }
        },
      ),
      LessonStep(
        'Testa, spalle e bacino',
        'La testa occupa la prima misura. Le spalle sono a circa un terzo della seconda e larghe quasi due teste. '
            'Il bacino è alla fine della quarta misura, un po\' più stretto delle spalle.',
        (c, p) {
          _ov(c, p, 500, 106, 82, 112);
          _l(c, p, 485, 162, 485, 195);
          _l(c, p, 515, 162, 515, 195);
          _l(c, p, 390, 205, 610, 205);
          _l(c, p, 420, 480, 580, 480);
        },
      ),
      LessonStep(
        'Il busto',
        'Collegare spalle, vita (sulla terza misura, più stretta) e fianchi. Un ovale indica il torace.',
        (c, p) {
          _poly(c, p, [390, 205, 435, 380, 420, 480]);
          _poly(c, p, [610, 205, 565, 380, 580, 480]);
          _ov(c, p, 500, 275, 180, 170);
          _poly(c, p, [420, 480, 500, 530, 580, 480]);
        },
      ),
      LessonStep(
        'Le braccia',
        'Dalla spalla al gomito (all\'altezza della vita) e dal gomito al polso (all\'altezza del cavallo). '
            'Le mani arrivano a metà coscia.',
        (c, p) {
          _ci(c, p, 390, 210, 16);
          _ci(c, p, 610, 210, 16);
          _poly(c, p, [390, 210, 368, 385, 360, 525]);
          _poly(c, p, [610, 210, 632, 385, 640, 525]);
          _ci(c, p, 368, 385, 13);
          _ci(c, p, 632, 385, 13);
          _ov(c, p, 357, 570, 36, 80);
          _ov(c, p, 643, 570, 36, 80);
        },
      ),
      LessonStep(
        'Le gambe',
        'Le ginocchia cadono alla fine della sesta misura, le caviglie appena sopra l\'ottava. '
            'Le gambe sono lunghe circa metà dell\'altezza totale.',
        (c, p) {
          _poly(c, p, [455, 500, 450, 725, 455, 915]);
          _poly(c, p, [545, 500, 550, 725, 545, 915]);
          _ci(c, p, 450, 725, 15);
          _ci(c, p, 550, 725, 15);
          _poly(c, p, [455, 915, 420, 945, 470, 945]);
          _poly(c, p, [545, 915, 580, 945, 530, 945]);
        },
      ),
      LessonStep(
        'Il contorno',
        'Attorno allo schema disegnare i volumi: collo, braccia e gambe come cilindri che si assottigliano '
            'verso polsi e caviglie, con i muscoli appena accennati.',
        (c, p) {
          _curve(c, p, [470, 165, 465, 195, 400, 210, 380, 260, 372, 330, 360, 400, 348, 480, 345, 530]);
          _curve(c, p, [530, 165, 535, 195, 600, 210, 620, 260, 628, 330, 640, 400, 652, 480, 655, 530]);
          _curve(c, p, [415, 260, 425, 360, 430, 420, 415, 480, 420, 560, 428, 650, 438, 725, 432, 800, 440, 910]);
          _curve(c, p, [585, 260, 575, 360, 570, 420, 585, 480, 580, 560, 572, 650, 562, 725, 568, 800, 560, 910]);
          _curve(c, p, [490, 545, 495, 640, 478, 725, 470, 820, 470, 910]);
          _curve(c, p, [510, 545, 505, 640, 522, 725, 530, 820, 530, 910]);
        },
      ),
    ],
  ),
  Lesson(
    id: 'mani',
    area: 'Ritratto',
    title: 'Le mani',
    subtitle: 'Palmo, dita e pollice',
    intro: 'La mano si semplifica in un palmo quasi quadrato e cinque dita fatte di segmenti. '
        'Il dito medio è lungo circa quanto il palmo.',
    tips: [
      'Le nocche non sono allineate: formano un arco.',
      'Ogni dito ha tre falangi (il pollice due) che si accorciano verso la punta.',
      'Usare la propria mano come modello davanti a sé.',
    ],
    steps: [
      LessonStep(
        'Il palmo',
        'Disegnare un quadrato con gli angoli arrotondati, un po\' più stretto verso il polso.',
        (c, p) {
          c.drawRRect(RRect.fromLTRBR(370, 520, 630, 780, const Radius.circular(40)), p);
          _l(c, p, 410, 780, 420, 880);
          _l(c, p, 590, 780, 580, 880);
        },
      ),
      LessonStep(
        'L\'arco delle dita',
        'Le punte delle dita formano un arco: il medio è il più lungo, l\'anulare e l\'indice quasi uguali, il mignolo il più corto. '
            'Disegnare l\'arco e una linea per ciascun dito.',
        (c, p) {
          _curve(c, p, [380, 360, 450, 270, 520, 255, 590, 290, 625, 370]);
          _l(c, p, 400, 525, 388, 345);
          _l(c, p, 463, 515, 452, 275);
          _l(c, p, 527, 515, 527, 258);
          _l(c, p, 590, 525, 605, 300);
        },
      ),
      LessonStep(
        'Le articolazioni',
        'Segnare con piccoli cerchi le nocche e le due articolazioni di ogni dito. Le falangi si accorciano verso la punta.',
        (c, p) {
          for (final f in const [
            [400.0, 525.0, 388.0, 345.0],
            [463.0, 515.0, 452.0, 275.0],
            [527.0, 515.0, 527.0, 258.0],
            [590.0, 525.0, 605.0, 300.0],
          ]) {
            for (final t in [0.0, 0.42, 0.72]) {
              _ci(c, p, f[0] + (f[2] - f[0]) * t, f[1] + (f[3] - f[1]) * t, 14);
            }
          }
        },
      ),
      LessonStep(
        'Il pollice',
        'Il pollice parte dal lato del palmo, vicino al polso, e ha due falangi più un grosso muscolo alla base.',
        (c, p) {
          _curve(c, p, [385, 720, 330, 660, 290, 600, 270, 540]);
          _ci(c, p, 320, 640, 16);
          _ci(c, p, 285, 575, 14);
          _curve(c, p, [380, 760, 330, 700, 300, 660]);
        },
      ),
      LessonStep(
        'Il contorno delle dita',
        'Rivestire le linee con forme a cilindro, leggermente più larghe alle articolazioni. '
            'Arrotondare le punte e accennare le unghie.',
        (c, p) {
          void finger(double x0, double y0, double x1, double y1, double w) {
            final d = Offset(x1 - x0, y1 - y0);
            final l = d.distance;
            final n = Offset(-d.dy / l, d.dx / l) * w;
            final a1 = Offset(x0, y0) + n, a2 = Offset(x1, y1) + n;
            final b1 = Offset(x0, y0) - n, b2 = Offset(x1, y1) - n;
            c.drawLine(a1, a2, p);
            c.drawLine(b1, b2, p);
            c.drawArc(Rect.fromCircle(center: Offset(x1, y1), radius: w), math.atan2(n.dy, n.dx) - math.pi,
                -math.pi, false, p);
            _ov(c, p, x1 + (x0 - x1) * 0.08, y1 + (y0 - y1) * 0.08, w * 1.1, w * 1.5);
          }

          finger(400, 525, 388, 345, 22);
          finger(463, 515, 452, 275, 24);
          finger(527, 515, 527, 258, 24);
          finger(590, 525, 605, 300, 22);
          finger(320, 640, 270, 540, 26);
        },
      ),
    ],
  ),
  Lesson(
    id: 'piedi',
    area: 'Ritratto',
    title: 'I piedi',
    subtitle: 'Di profilo',
    intro: 'Visto di lato, il piede è un cuneo: alto alla caviglia, basso verso le dita. '
        'Il tallone è arrotondato e l\'arco plantare si solleva tra tallone e pianta.',
    tips: [
      'La caviglia interna è più alta di quella esterna.',
      'Il piede è lungo circa quanto l\'avambraccio.',
    ],
    steps: [
      LessonStep(
        'Il cuneo',
        'Disegnare un triangolo: un vertice alla caviglia, uno al tallone e uno alla punta delle dita.',
        (c, p) {
          _poly(c, p, [450, 330, 380, 650, 820, 670], close: true);
        },
      ),
      LessonStep(
        'Tallone, pianta, caviglia',
        'Aggiungere tre cerchi: uno grande per il tallone, uno per la pianta (sotto le dita) e uno piccolo per l\'osso della caviglia.',
        (c, p) {
          _ci(c, p, 420, 610, 55);
          _ci(c, p, 700, 640, 40);
          _ci(c, p, 455, 450, 28);
        },
      ),
      LessonStep(
        'Il contorno',
        'Unire le forme: dalla gamba scendere lungo il collo del piede fino alle dita; '
            'sotto, la pianta tocca terra al tallone e sotto le dita, con l\'arco sollevato in mezzo.',
        (c, p) {
          _curve(c, p, [470, 200, 480, 330, 520, 450, 620, 540, 760, 600, 830, 640, 825, 670]);
          _curve(c, p, [400, 200, 395, 400, 370, 560, 365, 640, 410, 668]);
          _curve(c, p, [410, 668, 500, 660, 560, 645, 650, 670, 825, 672]);
        },
      ),
      LessonStep(
        'Le dita',
        'Suddividere la parte anteriore: l\'alluce è il più grosso, le altre dita si vedono come piccole curve. Accennare l\'unghia.',
        (c, p) {
          _curve(c, p, [760, 600, 790, 610, 815, 630]);
          _curve(c, p, [740, 615, 770, 625, 790, 650]);
          _ov(c, p, 805, 625, 30, 16);
        },
      ),
    ],
  ),

  // =========================== NATURA ===========================
  Lesson(
    id: 'paesaggio',
    area: 'Natura',
    title: 'Il paesaggio',
    subtitle: 'Orizzonte, prospettiva e piani',
    intro: 'Un paesaggio è costruito per piani: primo piano, piano intermedio e sfondo. '
        'La linea dell\'orizzonte e il punto di fuga danno profondità.',
    tips: [
      'Le cose lontane sono più piccole, più chiare e con meno dettagli.',
      'Non mettere l\'orizzonte esattamente a metà: in alto o in basso il disegno è più interessante.',
    ],
    steps: [
      LessonStep(
        'La linea dell\'orizzonte',
        'Tracciare una linea orizzontale un po\' sopra la metà del foglio. È all\'altezza degli occhi di chi guarda.',
        (c, p) {
          _l(c, p, 40, 520, 960, 520);
        },
      ),
      LessonStep(
        'Il punto di fuga',
        'Scegliere un punto sull\'orizzonte: tutte le linee parallele che si allontanano (bordi della strada, file di alberi) convergono lì.',
        (c, p) {
          _ci(c, p, 560, 520, 8);
          _dash(c, p, 240, 980, 560, 520);
          _dash(c, p, 860, 980, 560, 520);
        },
      ),
      LessonStep(
        'Le montagne sullo sfondo',
        'Disegnare due catene di montagne sovrapposte: quella più lontana più alta e semplice, quella davanti più bassa.',
        (c, p) {
          _poly(c, p, [40, 470, 180, 330, 290, 420, 420, 270, 560, 430, 700, 300, 860, 440, 960, 380]);
          _curve(c, p, [40, 500, 200, 440, 380, 490, 560, 450, 760, 500, 960, 470]);
        },
      ),
      LessonStep(
        'Strada e colline',
        'Seguendo le linee di fuga, disegnare la strada che si stringe verso l\'orizzonte e le colline ai lati.',
        (c, p) {
          _curve(c, p, [260, 980, 420, 760, 520, 600, 555, 525]);
          _curve(c, p, [840, 980, 700, 760, 600, 600, 565, 525]);
          _curve(c, p, [40, 640, 200, 600, 360, 620]);
          _curve(c, p, [760, 610, 880, 590, 960, 600]);
        },
      ),
      LessonStep(
        'Gli alberi in prospettiva',
        'Disegnare alcuni alberi lungo la strada: grandi davanti, sempre più piccoli verso il punto di fuga.',
        (c, p) {
          for (final t in const [
            [880.0, 860.0, 90.0],
            [770.0, 700.0, 60.0],
            [690.0, 610.0, 38.0],
            [630.0, 560.0, 22.0],
          ]) {
            final x = t[0], y = t[1], s = t[2];
            _l(c, p, x, y, x, y - s * 1.2);
            _ci(c, p, x, y - s * 1.7, s * 0.7);
          }
        },
      ),
      LessonStep(
        'Il cielo',
        'Completare con qualche nuvola leggera e il sole. Le nuvole vicino all\'orizzonte sono più piccole e schiacciate.',
        (c, p) {
          _ci(c, p, 220, 170, 60);
          _curve(c, p, [560, 200, 600, 160, 650, 175, 690, 150, 740, 185, 770, 210, 560, 210], close: true);
          _curve(c, p, [300, 300, 330, 285, 360, 290, 390, 280, 420, 300, 300, 300], close: true);
        },
      ),
    ],
  ),
  Lesson(
    id: 'albero',
    area: 'Natura',
    title: 'L\'albero',
    subtitle: 'Tronco, rami e chioma',
    intro: 'Un albero cresce come una serie di biforcazioni: il tronco si divide in rami, i rami in rametti, '
        'sempre più sottili. La chioma si costruisce a masse, non foglia per foglia.',
    tips: [
      'I rami si assottigliano a ogni biforcazione.',
      'Lasciare buchi nella chioma: il cielo che si vede tra le foglie rende l\'albero credibile.',
    ],
    steps: [
      LessonStep(
        'Il tronco',
        'Disegnare due linee che si allargano verso il basso, con le radici che si aprono a terra.',
        (c, p) {
          _curve(c, p, [470, 560, 465, 700, 455, 840, 410, 900]);
          _curve(c, p, [530, 560, 535, 700, 548, 840, 600, 900]);
          _l(c, p, 300, 905, 720, 905);
        },
      ),
      LessonStep(
        'I rami principali',
        'Dalla cima del tronco far partire due o tre rami a forma di Y, che salgono e si aprono.',
        (c, p) {
          _curve(c, p, [480, 580, 430, 480, 360, 400, 300, 350]);
          _curve(c, p, [520, 580, 570, 470, 640, 390, 700, 330]);
          _curve(c, p, [500, 570, 505, 450, 495, 330]);
          _curve(c, p, [400, 440, 420, 380, 410, 300]);
          _curve(c, p, [620, 420, 610, 350, 640, 280]);
        },
      ),
      LessonStep(
        'Le masse della chioma',
        'Attorno ai rami disegnare alcune forme tondeggianti che si sovrappongono: sono i gruppi di foglie.',
        (c, p) {
          _ci(c, p, 320, 340, 100);
          _ci(c, p, 500, 260, 140);
          _ci(c, p, 690, 330, 110);
          _ci(c, p, 420, 420, 90);
          _ci(c, p, 600, 420, 95);
        },
      ),
      LessonStep(
        'Il contorno della chioma',
        'Unire le masse con un contorno mosso, a piccole onde, lasciando qualche apertura. '
            'Aggiungere segni verticali per la corteccia e un\'ombra a terra.',
        (c, p) {
          final path = Path();
          const cx = 505.0, cy = 330.0;
          for (var i = 0; i <= 72; i++) {
            final a = i / 72 * math.pi * 2;
            final r = 250 + 22 * math.sin(a * 9) + 30 * math.cos(a * 2);
            final pt = Offset(cx + math.cos(a) * r * 1.05, cy + math.sin(a) * r * 0.7);
            if (i == 0) {
              path.moveTo(pt.dx, pt.dy);
            } else {
              path.lineTo(pt.dx, pt.dy);
            }
          }
          c.drawPath(path..close(), p);
          _l(c, p, 490, 650, 488, 760);
          _l(c, p, 515, 700, 518, 820);
          _ov(c, p, 505, 910, 420, 40);
        },
      ),
    ],
  ),
  Lesson(
    id: 'fiore',
    area: 'Natura',
    title: 'Il fiore',
    subtitle: 'Una margherita passo per passo',
    intro: 'I fiori hanno una struttura regolare attorno a un centro. Un cerchio guida aiuta a dare a tutti i petali la stessa lunghezza.',
    tips: [
      'I petali non sono mai identici: piccole variazioni rendono il fiore naturale.',
      'Lo stelo non è dritto come un righello: curva leggermente sotto il peso del fiore.',
    ],
    steps: [
      LessonStep(
        'Centro e cerchio guida',
        'Disegnare un piccolo cerchio per il centro e un cerchio più grande, leggero, che indica dove finiscono i petali.',
        (c, p) {
          _ci(c, p, 500, 380, 60);
          c.drawCircle(const Offset(500, 380), 210, p);
        },
      ),
      LessonStep(
        'I petali',
        'Disegnare i petali come mandorle allungate dal centro fino al cerchio guida, distribuiti in modo regolare tutto intorno.',
        (c, p) {
          for (var i = 0; i < 12; i++) {
            final a = i * math.pi / 6;
            c.drawPath(_petal(_pol(500, 380, 62, a), _pol(500, 380, 205, a + 0.05), 34), p);
          }
        },
      ),
      LessonStep(
        'Lo stelo',
        'Dal basso del fiore far scendere lo stelo con due linee parallele, leggermente curve.',
        (c, p) {
          _curve(c, p, [492, 590, 480, 720, 470, 960]);
          _curve(c, p, [508, 590, 497, 720, 488, 960]);
        },
      ),
      LessonStep(
        'Le foglie',
        'Aggiungere due foglie lungo lo stelo, con la nervatura centrale che segue la curva della foglia.',
        (c, p) {
          c.drawPath(_petal(const Offset(478, 780), const Offset(300, 690), 55), p);
          _curve(c, p, [478, 780, 390, 740, 300, 690]);
          c.drawPath(_petal(const Offset(485, 860), const Offset(660, 780), 50), p);
          _curve(c, p, [485, 860, 570, 830, 660, 780]);
        },
      ),
      LessonStep(
        'I dettagli',
        'Riempire il centro di piccoli puntini o cerchietti e segnare una o due linee leggere su ogni petalo.',
        (c, p) {
          for (var i = 0; i < 18; i++) {
            final a = i * 2.4;
            final r = 8 + (i % 6) * 8.0;
            _ci(c, p, 500 + math.cos(a) * r, 380 + math.sin(a) * r, 4);
          }
          for (var i = 0; i < 12; i++) {
            final a = i * math.pi / 6;
            final p1 = _pol(500, 380, 95, a + 0.03), p2 = _pol(500, 380, 165, a + 0.04);
            c.drawLine(p1, p2, p);
          }
        },
      ),
    ],
  ),
  Lesson(
    id: 'pianta',
    area: 'Natura',
    title: 'La pianta in vaso',
    subtitle: 'Foglie di forme diverse',
    intro: 'Una pianta in vaso è un ottimo esercizio per le foglie: ognuna si costruisce con la sua nervatura centrale, poi il contorno.',
    tips: [
      'Disegnare prima la nervatura: dà la direzione e la curvatura della foglia.',
      'Alcune foglie si vedono di scorcio, più corte e larghe: variarle rende la pianta viva.',
    ],
    steps: [
      LessonStep(
        'Il vaso',
        'Disegnare un trapezio più largo in alto, con il bordo superiore come una fascia e un\'ellisse per l\'apertura.',
        (c, p) {
          _poly(c, p, [340, 640, 660, 640, 615, 930, 385, 930], close: true);
          c.drawRect(const Rect.fromLTRB(325, 600, 675, 650), p);
          _ov(c, p, 500, 600, 350, 40);
        },
      ),
      LessonStep(
        'Gli steli',
        'Dal centro del vaso far partire alcuni steli curvi che si aprono a ventaglio.',
        (c, p) {
          _curve(c, p, [500, 600, 470, 450, 380, 330]);
          _curve(c, p, [500, 600, 520, 430, 560, 250]);
          _curve(c, p, [500, 600, 600, 480, 700, 380]);
          _curve(c, p, [500, 600, 420, 520, 300, 480]);
          _curve(c, p, [500, 600, 580, 560, 710, 540]);
        },
      ),
      LessonStep(
        'Le foglie',
        'In cima a ogni stelo disegnare una foglia: a mandorla, a cuore o allungata. La nervatura è la continuazione dello stelo.',
        (c, p) {
          c.drawPath(_petal(const Offset(380, 330), const Offset(270, 180), 70), p);
          c.drawPath(_petal(const Offset(560, 250), const Offset(590, 90), 60), p);
          c.drawPath(_petal(const Offset(700, 380), const Offset(860, 300), 65), p);
          c.drawPath(_petal(const Offset(300, 480), const Offset(140, 440), 55), p);
          c.drawPath(_petal(const Offset(710, 540), const Offset(880, 560), 45), p);
        },
      ),
      LessonStep(
        'Nervature',
        'Su ogni foglia tracciare la nervatura centrale e alcune nervature secondarie oblique.',
        (c, p) {
          for (final f in const [
            [380.0, 330.0, 270.0, 180.0],
            [560.0, 250.0, 590.0, 90.0],
            [700.0, 380.0, 860.0, 300.0],
            [300.0, 480.0, 140.0, 440.0],
            [710.0, 540.0, 880.0, 560.0],
          ]) {
            final a = Offset(f[0], f[1]), b = Offset(f[2], f[3]);
            c.drawLine(a, b, p);
            final d = b - a;
            final n = Offset(-d.dy, d.dx) / d.distance;
            for (final t in [0.3, 0.5, 0.7]) {
              final m = Offset.lerp(a, b, t)!;
              c.drawLine(m, m + d * 0.12 + n * 30, p);
              c.drawLine(m, m + d * 0.12 - n * 30, p);
            }
          }
        },
      ),
    ],
  ),
  Lesson(
    id: 'gatto',
    area: 'Natura',
    title: 'Il gatto seduto',
    subtitle: 'Animali con le forme semplici',
    intro: 'Quasi tutti gli animali si possono costruire con cerchi e ovali. Il gatto seduto è una pera: '
        'testa tonda in alto, corpo a goccia sotto.',
    tips: [
      'Le orecchie sono triangoli con la base larga, posti ai lati della testa.',
      'La coda avvolta attorno alle zampe chiude la forma e la rende armoniosa.',
    ],
    steps: [
      LessonStep(
        'Testa e corpo',
        'Disegnare un cerchio per la testa e un grande ovale sotto, più largo in basso, per il corpo.',
        (c, p) {
          _ci(c, p, 470, 300, 110);
          _ov(c, p, 510, 640, 340, 420);
        },
      ),
      LessonStep(
        'Orecchie e collo',
        'Aggiungere due orecchie triangolari ai lati in alto della testa e collegare testa e corpo con due linee morbide.',
        (c, p) {
          _poly(c, p, [385, 235, 380, 120, 455, 195]);
          _poly(c, p, [500, 192, 580, 130, 568, 245]);
          _curve(c, p, [380, 350, 370, 420, 360, 480]);
          _curve(c, p, [570, 340, 610, 400, 640, 460]);
        },
      ),
      LessonStep(
        'Il muso',
        'Linee guida a croce sulla testa; sulla linea orizzontale due occhi a mandorla, sotto un piccolo naso triangolare '
            'e la bocca a forma di Y. Aggiungere i baffi.',
        (c, p) {
          _eye(c, p, 430, 290, 52);
          _eye(c, p, 520, 290, 52);
          _poly(c, p, [465, 330, 485, 330, 475, 342], close: true);
          _poly(c, p, [475, 342, 475, 355]);
          _curve(c, p, [455, 365, 465, 360, 475, 355, 485, 360, 495, 365]);
          for (final dy in [-8.0, 4.0, 16.0]) {
            _l(c, p, 440, 345 + dy, 330, 335 + dy * 2);
            _l(c, p, 510, 345 + dy, 620, 335 + dy * 2);
          }
        },
      ),
      LessonStep(
        'Zampe e coda',
        'Le zampe anteriori scendono dritte dal petto; sotto, due piccoli ovali per le zampe. '
            'La coda parte dal dietro e si avvolge sul davanti.',
        (c, p) {
          _l(c, p, 440, 520, 435, 820);
          _l(c, p, 490, 520, 492, 820);
          _l(c, p, 520, 540, 525, 820);
          _l(c, p, 570, 540, 575, 820);
          _ov(c, p, 462, 830, 70, 32);
          _ov(c, p, 548, 830, 70, 32);
          _curve(c, p, [660, 780, 720, 860, 640, 880, 500, 875, 380, 860]);
          _curve(c, p, [650, 800, 690, 850, 630, 860, 500, 855, 380, 845]);
        },
      ),
      LessonStep(
        'Pelo e strisce',
        'Ripassare il contorno con piccoli tratti per il pelo, soprattutto su guance e petto, e aggiungere qualche striscia curva.',
        (c, p) {
          for (var i = 0; i < 4; i++) {
            _curve(c, p, [600 + i * 12.0, 520 + i * 60.0, 640 + i * 10.0, 540 + i * 60.0, 660 + i * 8.0, 575 + i * 60.0]);
          }
          _curve(c, p, [440, 205, 450, 230, 445, 250]);
          _curve(c, p, [470, 200, 475, 228, 470, 250]);
          _curve(c, p, [500, 205, 495, 230, 498, 250]);
        },
      ),
    ],
  ),
  Lesson(
    id: 'uccello',
    area: 'Natura',
    title: 'L\'uccellino',
    subtitle: 'Su un ramo',
    intro: 'Un uccellino è un ovale per il corpo e un cerchio per la testa. Becco, ala e coda si aggiungono a queste due forme.',
    tips: [
      'L\'occhio va un po\' sopra la linea del becco.',
      'Le penne della coda e dell\'ala si disegnano a gruppi, come ventagli.',
    ],
    steps: [
      LessonStep(
        'Corpo e testa',
        'Disegnare un ovale inclinato per il corpo e un cerchio che si sovrappone in alto a sinistra per la testa.',
        (c, p) {
          c.save();
          c.translate(540, 560);
          c.rotate(-0.35);
          _ov(c, p, 0, 0, 400, 260);
          c.restore();
          _ci(c, p, 340, 420, 95);
        },
      ),
      LessonStep(
        'Becco e occhio',
        'Aggiungere un piccolo becco a triangolo davanti alla testa e un occhio rotondo appena sopra.',
        (c, p) {
          _poly(c, p, [252, 415, 180, 440, 255, 455]);
          _ci(c, p, 315, 400, 16);
        },
      ),
      LessonStep(
        'Ala e coda',
        'Sul corpo disegnare l\'ala come una grande goccia che va verso la coda. La coda esce dal fondo del corpo come un ventaglio.',
        (c, p) {
          _curve(c, p, [420, 500, 540, 450, 680, 500, 760, 560, 620, 600, 460, 580], close: true);
          _poly(c, p, [710, 620, 900, 700, 880, 740, 720, 660]);
          _poly(c, p, [700, 640, 870, 760, 840, 790, 690, 670]);
        },
      ),
      LessonStep(
        'Zampe e ramo',
        'Sotto il corpo due zampe sottili che si aggrappano a un ramo diagonale.',
        (c, p) {
          _l(c, p, 500, 660, 490, 760);
          _l(c, p, 560, 655, 560, 760);
          _curve(c, p, [150, 820, 400, 760, 700, 740, 950, 700]);
          _curve(c, p, [150, 850, 400, 790, 700, 770, 950, 730]);
        },
      ),
      LessonStep(
        'Le penne',
        'Sull\'ala segnare file di penne a squame e lunghe penne remiganti verso il fondo. Qualche tratto leggero sul petto.',
        (c, p) {
          for (var i = 0; i < 4; i++) {
            final x = 470 + i * 55.0;
            c.drawArc(Rect.fromCircle(center: Offset(x, 515 + i * 6.0), radius: 26), 0, math.pi, false, p);
          }
          for (var i = 0; i < 3; i++) {
            _curve(c, p, [560 + i * 40.0, 560.0, 640 + i * 35.0, 575.0, 720 + i * 20.0, 580.0]);
          }
        },
      ),
    ],
  ),
];

List<Lesson> lessonsOf(String area) => kLessons.where((l) => l.area == area).toList();

/// Disegna la lezione fino al passo [upTo] incluso, in un rettangolo [box].
/// I passi precedenti in [past], quello corrente in [current].
void paintLesson(Canvas c, Lesson lesson, int upTo, Rect box,
    {required Color past, required Color current, double width = 4, bool finalStyle = false}) {
  c.save();
  c.translate(box.left, box.top);
  final s = math.min(box.width, box.height) / 1000;
  c.translate((box.width - 1000 * s) / 2, (box.height - 1000 * s) / 2);
  c.scale(s);
  for (var i = 0; i <= upTo && i < lesson.steps.length; i++) {
    final isCur = i == upTo && !finalStyle;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = isCur ? width * 1.25 : width
      ..color = isCur ? current : past;
    lesson.steps[i].draw(c, p);
  }
  c.restore();
}
