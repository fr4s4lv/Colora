import 'package:flutter/material.dart';

import '../app_services.dart';
import '../engine/document.dart';
import '../engine/lessons.dart';
import '../engine/paper.dart';
import 'dialogs.dart';
import 'editor_screen.dart';
import 'theme.dart';

/// Elenco delle lezioni del corso di disegno.
class CourseScreen extends StatelessWidget {
  final AppServices app;
  const CourseScreen({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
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
                  const Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Corso di disegno',
                          style: TextStyle(color: Studio.text, fontSize: 26, fontWeight: FontWeight.w800)),
                      Text('Lezioni passo per passo, con esercizio guidato sul foglio',
                          style: TextStyle(color: Studio.textDim, fontSize: 13.5)),
                    ]),
                  ),
                ]),
              ),
            ),
            for (final area in kLessonAreas) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 22, 28, 12),
                  child: Text(area, style: const TextStyle(color: Studio.text, fontSize: 18, fontWeight: FontWeight.w700)),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 230,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.78,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) {
                      final l = lessonsOf(area)[i];
                      return _LessonCard(
                        lesson: l,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => LessonScreen(app: app, lesson: l)),
                        ),
                      );
                    },
                    childCount: lessonsOf(area).length,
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

class _LessonCard extends StatelessWidget {
  final Lesson lesson;
  final VoidCallback onTap;
  const _LessonCard({required this.lesson, required this.onTap});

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
              child: Container(
                margin: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Studio.paper, borderRadius: BorderRadius.circular(10)),
                child: CustomPaint(painter: LessonPainter(lesson, lesson.steps.length - 1, finalStyle: true)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(lesson.title, style: const TextStyle(color: Studio.text, fontSize: 14.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('${lesson.subtitle} · ${lesson.steps.length} passi',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Studio.textDim, fontSize: 12)),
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
        paper: PaperType.drawing,
        textures: widget.app.textures,
      ),
    );
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => EditorScreen(app: widget.app, doc: doc, lesson: lesson),
    ));
    if (doc.dirty) await widget.app.store.save(doc);
  }

  @override
  Widget build(BuildContext context) {
    final n = lesson.steps.length;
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
              painter: LessonPainter(lesson, step < 0 ? n - 1 : step, finalStyle: step < 0),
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
        const SizedBox(height: 12),
        Text(lesson.intro, style: const TextStyle(color: Studio.text, fontSize: 15.5, height: 1.5)),
        const SizedBox(height: 18),
        const Text('CONSIGLI', style: Studio.label),
        const SizedBox(height: 8),
        for (final t in lesson.tips)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(
                padding: EdgeInsets.only(top: 3),
                child: Icon(Icons.lightbulb_outline_rounded, size: 17, color: Studio.accent),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(t, style: const TextStyle(color: Studio.textDim, fontSize: 14, height: 1.45))),
            ]),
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
      ]);
    }

    final dots = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = -1; i < n; i++)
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
      if (step < n - 1)
        FilledButton.icon(
          onPressed: () => setState(() => step++),
          icon: const Icon(Icons.chevron_right_rounded),
          label: Text(step < 0 ? 'Inizia' : 'Avanti'),
        ),
      const Spacer(),
      FilledButton.tonalIcon(
        onPressed: _practice,
        icon: const Icon(Icons.edit_rounded),
        label: const Text('Prova a disegnare'),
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
