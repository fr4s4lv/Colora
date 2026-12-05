import 'package:flutter/material.dart';

import '../app_services.dart';
import '../engine/named_colors.dart';
import 'color_picker.dart';
import 'theme.dart';

/// Sezione «Colori»: ruota, tavolozze personali e colori con nome.
/// Il colore scelto diventa quello degli strumenti.
class ColorsScreen extends StatefulWidget {
  final AppServices app;
  const ColorsScreen({super.key, required this.app});

  @override
  State<ColorsScreen> createState() => _ColorsScreenState();
}

class _ColorsScreenState extends State<ColorsScreen> {
  late Color current = Color(widget.app.settings.lastColor);

  void _pick(Color c) {
    setState(() => current = c);
    widget.app.settings.lastColor = c.toARGB32();
    widget.app.settings.save();
  }

  NamedColor? _nameOf(Color c) {
    final v = c.toARGB32();
    for (final cat in kCatalogs) {
      for (final n in cat.colors) {
        if (n.argb == v) return n;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final named = _nameOf(current);
    final hex = '#${(current.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
    final header = Row(children: [
      StudioIconButton(
        icon: Icons.arrow_back_ios_new_rounded,
        tooltip: 'Indietro',
        onPressed: () => Navigator.pop(context),
      ),
      const SizedBox(width: 6),
      const Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Colori', style: TextStyle(color: Studio.text, fontSize: 26, fontWeight: FontWeight.w800)),
          Text('Il colore scelto qui diventa quello di matite, pennelli e secchiello',
              style: TextStyle(color: Studio.textDim, fontSize: 13.5)),
        ]),
      ),
    ]);
    final active = Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: Studio.panelSolid, borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: current,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0x40FFFFFF)),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('COLORE ATTIVO', style: Studio.label),
            const SizedBox(height: 2),
            Text(named?.name ?? 'Colore personalizzato',
                style: const TextStyle(color: Studio.text, fontSize: 17, fontWeight: FontWeight.w700)),
            Text(named == null ? hex : '${named.code} · $hex',
                style: const TextStyle(color: Studio.textDim, fontSize: 12.5)),
          ]),
        ),
      ]),
    );
    final left = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      active,
      const SizedBox(height: 16),
      Center(child: ColorWheel(color: current, size: 260, onChanged: _pick)),
      const SizedBox(height: 12),
      HexField(color: current, onChanged: _pick),
      const SizedBox(height: 18),
      PaletteTabs(
        current: current,
        recent: const [],
        onPick: _pick,
        swatch: 28,
        settings: widget.app.settings,
      ),
    ]);
    return Scaffold(
      backgroundColor: Studio.bgDeep,
      body: SafeArea(
        child: LayoutBuilder(builder: (context, cons) {
          final wide = cons.maxWidth >= 900;
          if (wide) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 24, 16),
              child: Column(children: [
                header,
                const SizedBox(height: 18),
                Expanded(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const SizedBox(width: 12),
                    SizedBox(width: 330, child: SingleChildScrollView(child: left)),
                    const SizedBox(width: 28),
                    Expanded(child: NamedColorPicker(current: current, onPick: _pick, large: true)),
                  ]),
                ),
              ]),
            );
          }
          return DefaultTabController(
            length: 2,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Column(children: [
                header,
                const TabBar(tabs: [Tab(text: 'Ruota e tavolozze'), Tab(text: 'Colori con nome')]),
                const SizedBox(height: 10),
                Expanded(
                  child: TabBarView(children: [
                    SingleChildScrollView(padding: const EdgeInsets.only(left: 8), child: left),
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: NamedColorPicker(current: current, onPick: _pick, large: true),
                    ),
                  ]),
                ),
              ]),
            ),
          );
        }),
      ),
    );
  }
}
