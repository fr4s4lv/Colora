import 'dart:math' as math;
import 'dart:ui';

import 'lesson_core.dart';
import 'lessons_colore.dart';
import 'lessons_fondamenti.dart';
import 'lessons_natura.dart';
import 'lessons_oggetti.dart';
import 'lessons_pittura.dart';
import 'lessons_ritratto.dart';
import 'plates.dart';

export 'lesson_core.dart' show Lesson, LessonStep, LessonArea;
export 'plates.dart' show loadPlates, plateImage, kPlateCredit, plateCredit;

/// Sezioni del corso, nell'ordine in cui conviene seguirle.
const List<LessonArea> kLessonAreas = [
  LessonArea('Fondamenti', 'Tratto, forme solide, luce e prospettiva: le basi che servono in tutte le altre sezioni.'),
  LessonArea('Ritratto', 'Il volto, i suoi elementi e le espressioni; la figura umana, il movimento, mani e piedi.'),
  LessonArea('Natura', 'Paesaggio, cielo, acqua, rocce, alberi, fiori e animali.'),
  LessonArea('Natura morta', 'Oggetti su un tavolo: volumi, ellissi, vetro, stoffa e composizione.'),
  LessonArea('Colore', 'Il cerchio cromatico, le armonie, valore e saturazione, colorare con volume.'),
  ...kPitturaAree,
];

final List<Lesson> kLessons = [...kFondamenti, ...kRitratto, ...kNatura, ...kNaturaMorta, ...kColore, ...kPittura];

List<Lesson> lessonsOf(String area, {String course = 'disegno'}) =>
    kLessons.where((l) => l.area == area && l.course == course).toList();

List<LessonArea> areasOf(String course) => kLessonAreas.where((a) => a.course == course).toList();

List<Lesson> lessonsOfCourse(String course) => kLessons.where((l) => l.course == course).toList();

Lesson? lessonById(String id) {
  for (final l in kLessons) {
    if (l.id == id) return l;
  }
  return null;
}

/// Disegna i passi da 0 a [upTo] dentro [box]. Il passo corrente è in [current],
/// i precedenti in [past]. Con [finalStyle] tutto è nel colore [past] e le linee
/// guida restano appena visibili, come in un disegno finito.
void paintLesson(Canvas c, Lesson lesson, int upTo, Rect box,
    {required Color past, required Color current, double width = 4, bool finalStyle = false}) {
  c.save();
  c.clipRect(box);
  c.translate(box.left, box.top);
  final s = math.min(box.width, box.height) / 1000;
  c.translate((box.width - 1000 * s) / 2, (box.height - 1000 * s) / 2);
  c.scale(s);
  // Disegno finito: la tavola della lezione, se c'è.
  if (finalStyle && lesson.plate != null && drawPlate(c, lesson.plate!)) {
    c.restore();
    return;
  }
  // Una tavola copre i passi precedenti: si parte dall'ultima tavola visibile.
  var from = 0;
  for (var i = 0; i <= upTo && i < lesson.steps.length; i++) {
    final pl = lesson.steps[i].plate;
    if (pl != null && plateImage(pl) != null) from = i;
  }
  for (var i = from; i <= upTo && i < lesson.steps.length; i++) {
    final step = lesson.steps[i];
    if (i == from && step.plate != null) drawPlate(c, step.plate!);
    final isCur = i == upTo && !finalStyle;
    final k = LessonInk(isCur ? current : past, current: isCur, finished: finalStyle, guideStep: step.guide);
    step.draw(c, k);
  }
  c.restore();
}
