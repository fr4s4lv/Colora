import 'package:flutter/material.dart';

import '../app_services.dart';
import '../engine/document.dart';
import '../engine/lessons.dart';
import '../engine/paper.dart';
import 'dialogs.dart';
import 'editor_screen.dart';
import 'reference.dart';
import 'theme.dart';

/// Elenco delle lezioni di un corso (disegno o pittura), diviso in sezioni.
class CourseScreen extends StatefulWidget {
  final AppServices app;
  final String course;
  const CourseScreen({super.key, required this.app, this.course = 'disegno'});

  @override
  State<CourseScreen> createState() => _CourseScreenState();
}

class _CourseScreenState extends State<CourseScreen> {
  Set<String> get done => widget.app.settings.completedLessons;

  Future<void> _open(Lesson l) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LessonScreen(app: widget.app, lesson: l)));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    final pittura = course == 'pittura';
    final all = lessonsOfCourse(course);
    final total = all.length;
    final completed = all.where((l) => done.contains(l.id)).length;
    return Scaffold(
      backgroundColor: Studio.bgDeep,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 24, 4),
                child: Row(children: [
                  StudioIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    tooltip: 'Indietro',
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(pittura ? 'Corso di pittura' : 'Corso di disegno',
                          style: const TextStyle(color: Studio.text, fontSize: 26, fontWeight: FontWeight.w800)),
                      Text(
                          pittura
                              ? 'Materiali, colore e tecniche, con opere dei maestri da studiare e copiare'
                              : 'Lezioni passo per passo, con esercizio guidato sul foglio',
                          style: const TextStyle(color: Studio.textDim, fontSize: 13.5)),
                    ]),
                  ),
                  SizedBox(
                    width: 220,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text('$completed di $total lezioni completate',
                          style: const TextStyle(color: Studio.textDim, fontSize: 12.5)),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: total == 0 ? 0 : completed / total,
                          minHeight: 6,
                          backgroundColor: const Color(0x22FFFFFF),
                          color: Studio.accent,
                        ),
                      ),
                    ]),
                  ),
                ]),
              ),
            ),
            for (final area in areasOf(course)) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 26, 28, 12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Text(area.name,
                          style: const TextStyle(color: Studio.text, fontSize: 19, fontWeight: FontWeight.w700)),
                      const SizedBox(width: 10),
                      Text(
                        '${lessonsOf(area.name, course: course).where((l) => done.contains(l.id)).length}/${lessonsOf(area.name, course: course).length}',
                        style: const TextStyle(color: Studio.textDim, fontSize: 13),
                      ),
                    ]),
                    const SizedBox(height: 3),
                    Text(area.description, style: const TextStyle(color: Studio.textDim, fontSize: 13.5)),
                  ]),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 230,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.74,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) {
                      final l = lessonsOf(area.name, course: course)[i];
                      return _LessonCard(lesson: l, done: done.contains(l.id), onTap: () => _open(l));
                    },
                    childCount: lessonsOf(area.name, course: course).length,
                  ),
                ),
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }
}

Color _levelColor(String level) => switch (level) {
      'Intermedio' => const Color(0xFFE0A030),
      'Avanzato' => const Color(0xFFE0605A),
      _ => const Color(0xFF4CAF7A),
    };

class _Chip extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  const _Chip(this.text, this.color, {this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(40),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(110)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 13, color: color), const SizedBox(width: 4)],
        Text(text, style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

class _LessonCard extends StatelessWidget {
  final Lesson lesson;
  final bool done;
  final VoidCallback onTap;
  const _LessonCard({required this.lesson, required this.done, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Studio.panelSolid,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(children: [
                Positioned.fill(
                  child: Container(
                    margin: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Studio.paper, borderRadius: BorderRadius.circular(10)),
                    child: CustomPaint(painter: LessonPainter(lesson, lesson.steps.length - 1, finalStyle: true)),
                  ),
                ),
                if (done)
                  const Positioned(
                    top: 16,
                    right: 16,
                    child: CircleAvatar(
                      radius: 13,
                      backgroundColor: Color(0xFF4CAF7A),
                      child: Icon(Icons.check_rounded, size: 17, color: Colors.white),
                    ),
                  ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(lesson.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Studio.text, fontSize: 14.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(lesson.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Studio.textDim, fontSize: 12)),
                const SizedBox(height: 7),
                Row(children: [
                  _Chip(lesson.level, _levelColor(lesson.level)),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text('${lesson.minutes} min · ${lesson.steps.length} passi',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Studio.textDim, fontSize: 11.5)),
                  ),
                ]),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class LessonPainter extends CustomPainter {
  final Lesson lesson;
  final int step;
  final bool finalStyle;
  LessonPainter(this.lesson, this.step, {this.finalStyle = false});

  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(size.shortestSide * 0.04);
    paintLesson(
      canvas,
      lesson,
      step,
      r,
      past: finalStyle ? const Color(0xFF2E2A26) : const Color(0xFF9C968E),
      current: const Color(0xFF1F6FE0),
      width: finalStyle ? 6 : 5,
      finalStyle: finalStyle,
    );
  }

  @override
  bool shouldRepaint(covariant LessonPainter old) =>
      old.lesson != lesson || old.step != step || old.finalStyle != finalStyle;
}

/// Lettura di una lezione, passo per passo.
class LessonScreen extends StatefulWidget {
  final AppServices app;
  final Lesson lesson;
  const LessonScreen({super.key, required this.app, required this.lesson});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  int step = -1; // -1 = introduzione

  Lesson get lesson => widget.lesson;

  Future<void> _practice() async {
    final doc = await withBusy(
      context,
      CanvasDocument.create(
        name: 'Esercizio · ${lesson.title}',
        width: 2048,
        height: 2048,
        paper: lesson.paper == null
            ? PaperType.drawing
            : PaperType.values.firstWhere((p) => p.name == lesson.paper, orElse: () => PaperType.drawing),
        textures: widget.app.textures,
      ),
    );
    if (!mounted) return;
    // Metodo Bargue: la tavola come modello da copiare, con la griglia.
    ReferenceState? ref;
    final plate = lesson.practicePlate == null ? null : plateImage(lesson.practicePlate!);
    if (plate != null) {
      ref = ReferenceState();
      await ref.setImage(plate.clone());
      ref.grid = 4;
    }
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => EditorScreen(app: widget.app, doc: doc, lesson: lesson, reference: ref),
    ));
    if (doc.dirty) await widget.app.store.save(doc);
  }

  bool get _done => widget.app.settings.completedLessons.contains(lesson.id);

  Future<void> _toggleDone() async {
    final set = widget.app.settings.completedLessons;
    setState(() => _done ? set.remove(lesson.id) : set.add(lesson.id));
    await widget.app.settings.save();
  }

  Widget _section(String label, IconData icon, Color color, List<String> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: Studio.label),
        const SizedBox(height: 8),
        for (final t in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(padding: const EdgeInsets.only(top: 3), child: Icon(icon, size: 17, color: color)),
              const SizedBox(width: 8),
              Expanded(child: Text(t, style: const TextStyle(color: Studio.textDim, fontSize: 14, height: 1.45))),
            ]),
          ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final n = lesson.steps.length;
    final summary = step >= n;
    final drawing = Container(
      decoration: BoxDecoration(
        color: Studio.paper,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x80000000), blurRadius: 24, offset: Offset(0, 10))],
      ),
      child: AspectRatio(
        aspectRatio: 1,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: SizedBox.expand(
            key: ValueKey(step),
            child: CustomPaint(
              painter: LessonPainter(lesson, (step < 0 || summary) ? n - 1 : step, finalStyle: step < 0 || summary),
            ),
          ),
        ),
      ),
    );

    final Widget textPart;
    if (step < 0) {
      textPart = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(lesson.area.toUpperCase(), style: Studio.label.copyWith(color: Studio.accent)),
        const SizedBox(height: 6),
        Text(lesson.title, style: const TextStyle(color: Studio.text, fontSize: 26, fontWeight: FontWeight.w800)),
        Text(lesson.subtitle, style: const TextStyle(color: Studio.textDim, fontSize: 15)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 6, children: [
          _Chip(lesson.level, _levelColor(lesson.level), icon: Icons.signal_cellular_alt_rounded),
          _Chip('${lesson.minutes} minuti', Studio.textDim, icon: Icons.schedule_rounded),
          _Chip('$n passi', Studio.textDim, icon: Icons.format_list_numbered_rounded),
          if (_done) const _Chip('Completata', Color(0xFF4CAF7A), icon: Icons.check_rounded),
        ]),
        const SizedBox(height: 14),
        Text(lesson.intro, style: const TextStyle(color: Studio.text, fontSize: 15.5, height: 1.5)),
        _section('OBIETTIVI', Icons.flag_outlined, Studio.accent, lesson.goals),
        _section('MATERIALI', Icons.edit_outlined, Studio.accent, [lesson.materials]),
        _section('CONSIGLI', Icons.lightbulb_outline_rounded, Studio.accent, lesson.tips),
        if (lesson.usesPlates) ...[
          const SizedBox(height: 14),
          for (final credit in {for (final n in lesson.plateNames) plateCredit(n)})
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(credit, style: const TextStyle(color: Studio.textFaint, fontSize: 11.5, fontStyle: FontStyle.italic)),
            ),
        ],
      ]);
    } else if (summary) {
      textPart = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('RIEPILOGO', style: Studio.label.copyWith(color: Studio.accent)),
        const SizedBox(height: 6),
        Text(lesson.title, style: const TextStyle(color: Studio.text, fontSize: 23, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(
            '${lesson.course == 'pittura' ? 'Il quadro finito' : 'Il disegno finito'}. Prima di passare alla lezione successiva, '
            'controllare gli errori più comuni e fare almeno uno degli esercizi.',
            style: const TextStyle(color: Studio.text, fontSize: 15, height: 1.5)),
        _section('ERRORI FREQUENTI', Icons.error_outline_rounded, const Color(0xFFE0605A), lesson.mistakes),
        _section('ESERCIZI', Icons.fitness_center_rounded, const Color(0xFF4CAF7A), lesson.exercises),
        const SizedBox(height: 10),
        _done
            ? OutlinedButton.icon(
                onPressed: _toggleDone,
                icon: const Icon(Icons.check_circle_rounded, color: Color(0xFF4CAF7A)),
                label: const Text('Completata'),
              )
            : FilledButton.icon(
                onPressed: _toggleDone,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Segna come completata'),
              ),
      ]);
    } else {
      final s = lesson.steps[step];
      textPart = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('PASSO ${step + 1} DI $n', style: Studio.label.copyWith(color: Studio.accent)),
        const SizedBox(height: 6),
        Text(s.title, style: const TextStyle(color: Studio.text, fontSize: 23, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        Text(s.text, style: const TextStyle(color: Studio.text, fontSize: 15.5, height: 1.55)),
        if (s.tip != null) _section('CONSIGLIO', Icons.lightbulb_outline_rounded, Studio.accent, [s.tip!]),
        const SizedBox(height: 16),
        Row(children: [
          Container(width: 22, height: 3, color: const Color(0xFF1F6FE0)),
          const SizedBox(width: 8),
          const Text('linee di questo passo', style: TextStyle(color: Studio.textDim, fontSize: 12.5)),
          const SizedBox(width: 16),
          Container(width: 22, height: 3, color: const Color(0xFF9C968E)),
          const SizedBox(width: 8),
          const Text('passi precedenti', style: TextStyle(color: Studio.textDim, fontSize: 12.5)),
        ]),
        if (s.guide) ...[
          const SizedBox(height: 8),
          const Text('Linee di costruzione: tracciarle leggere, nel disegno finito quasi spariscono.',
              style: TextStyle(color: Studio.textDim, fontSize: 12.5, fontStyle: FontStyle.italic)),
        ],
      ]);
    }

    final dots = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = -1; i <= n; i++)
          GestureDetector(
            onTap: () => setState(() => step = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: i == step ? 22 : 9,
              height: 9,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: i == step ? Studio.accent : const Color(0x33FFFFFF),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
      ],
    );

    final buttons = Row(children: [
      OutlinedButton.icon(
        onPressed: step > -1 ? () => setState(() => step--) : null,
        icon: const Icon(Icons.chevron_left_rounded),
        label: const Text('Indietro'),
      ),
      const SizedBox(width: 10),
      if (step < n)
        FilledButton.icon(
          onPressed: () => setState(() => step++),
          icon: const Icon(Icons.chevron_right_rounded),
          label: Text(step < 0 ? 'Inizia' : (step == n - 1 ? 'Riepilogo' : 'Avanti')),
        ),
      const Spacer(),
      FilledButton.tonalIcon(
        onPressed: _practice,
        icon: const Icon(Icons.edit_rounded),
        label: Text(lesson.course == 'pittura' ? 'Prova a dipingere' : 'Prova a disegnare'),
      ),
    ]);

    return Scaffold(
      backgroundColor: Studio.bgDeep,
      body: SafeArea(
        child: LayoutBuilder(builder: (context, cons) {
          final wide = cons.maxWidth >= 820;
          final header = Row(children: [
            StudioIconButton(
              icon: Icons.arrow_back_ios_new_rounded,
              tooltip: 'Lezioni',
              onPressed: () => Navigator.pop(context),
            ),
            const SizedBox(width: 6),
            Expanded(child: Text(lesson.title, style: Studio.title, overflow: TextOverflow.ellipsis)),
            dots,
          ]);
          if (wide) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 28, 20),
              child: Column(children: [
                header,
                const SizedBox(height: 16),
                Expanded(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: Center(child: drawing)),
                    const SizedBox(width: 36),
                    Expanded(
                      flex: 4,
                      child: Column(children: [
                        Expanded(child: SingleChildScrollView(child: textPart)),
                        const SizedBox(height: 12),
                        buttons,
                      ]),
                    ),
                  ]),
                ),
              ]),
            );
          }
          return Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 16, 12),
            child: Column(children: [
              header,
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(left: 8),
                  child: Column(children: [drawing, const SizedBox(height: 18), textPart]),
                ),
              ),
              const SizedBox(height: 8),
              buttons,
            ]),
          );
        }),
      ),
    );
  }
}
