import 'package:flutter/material.dart';

import '../app_services.dart';
import '../engine/patterns.dart';
import 'dialogs.dart';
import 'theme.dart';
import 'tool_panels.dart';

/// Galleria dei motivi: si sfogliano per famiglia, nel colore scelto,
/// e si sceglie quello da usare con secchiello e pennelli.
class PatternsScreen extends StatefulWidget {
  final AppServices app;
  const PatternsScreen({super.key, required this.app});

  @override
  State<PatternsScreen> createState() => _PatternsScreenState();
}

class _PatternsScreenState extends State<PatternsScreen> {
  late Color color = Color(widget.app.settings.lastColor);

  static const _quick = [
    Color(0xFFC8102E), Color(0xFFE65100), Color(0xFFF2C12E), Color(0xFF2E7D32),
    Color(0xFF1E88E5), Color(0xFF1E3A8A), Color(0xFF8E24AA), Color(0xFFF48FB1),
    Color(0xFF6D4C41), Color(0xFF9E9E8E), Color(0xFF212121), Color(0xFFF2E6C9),
  ];

  void _open(PatternDef d) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Studio.panelSolid,
        title: Text(d.name),
        content: SizedBox(
          width: 420,
          height: 420,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: CustomPaint(painter: _BigPatternPainter(d.id, color)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Chiudi')),
          FilledButton.icon(
            onPressed: () {
              final st = widget.app.settings;
              st.patternId = d.id;
              st.lastColor = color.toARGB32();
              st.save();
              Navigator.pop(ctx);
              showMessage(context, '«${d.name}» è il motivo attivo: nel secchiello scegli «Motivo».');
              setState(() {});
            },
            icon: const Icon(Icons.format_color_fill_rounded),
            label: const Text('Usa questo motivo'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lib = PatternLibrary.instance;
    final active = widget.app.settings.patternId;
    return Scaffold(
      backgroundColor: Studio.bgDeep,
      body: SafeArea(
        child: CustomScrollView(slivers: [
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
                    const Text('Motivi', style: TextStyle(color: Studio.text, fontSize: 26, fontWeight: FontWeight.w800)),
                    Text('${lib.all.length} fantasie per secchiello e pennelli',
                        style: const TextStyle(color: Studio.textDim, fontSize: 13.5)),
                  ]),
                ),
              ]),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 10, 28, 4),
              child: Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                const Text('COLORE', style: Studio.label),
                for (final c in _quick)
                  GestureDetector(
                    onTap: () => setState(() => color = c),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(color: c == color ? Colors.white : const Color(0x33FFFFFF), width: c == color ? 3 : 1),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
          for (final fam in PatternFamily.values.where((f) => lib.all.any((d) => d.family == f))) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 22, 28, 10),
                child: Text(fam.label, style: const TextStyle(color: Studio.text, fontSize: 17, fontWeight: FontWeight.w700)),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 150,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.82,
                ),
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) {
                    final d = lib.all.where((x) => x.family == fam).elementAt(i);
                    final on = d.id == active;
                    return GestureDetector(
                      onTap: () => _open(d),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: on ? Studio.accent : Studio.line, width: on ? 2.5 : 1),
                              boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 8, offset: Offset(0, 3))],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: CustomPaint(painter: PatternSwatchPainter(d.id, color, PatternSecond.auto, 0)),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(d.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Studio.textDim, fontSize: 12)),
                      ]),
                    );
                  },
                  childCount: lib.all.where((x) => x.family == fam).length,
                ),
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ]),
      ),
    );
  }
}

class _BigPatternPainter extends CustomPainter {
  final String id;
  final Color color;
  _BigPatternPainter(this.id, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final lib = PatternLibrary.instance;
    final d = lib.def(id);
    canvas.drawRect(Offset.zero & size, Paint()..color = Studio.paper);
    if (d == null) return;
    // circa due ripetizioni e mezza in larghezza
    final p = lib.paint(PatternSpec(id, scale: size.width / 2.5 / d.size), color);
    if (p != null) canvas.drawRect(Offset.zero & size, p);
  }

  @override
  bool shouldRepaint(covariant _BigPatternPainter old) => old.id != id || old.color != color;
}
