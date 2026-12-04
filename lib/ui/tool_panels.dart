import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../engine/brushes.dart';
import '../engine/spiro.dart';
import '../engine/stroke.dart';
import '../engine/textures.dart';
import 'color_picker.dart';
import 'editor_controller.dart';

/// Barra degli strumenti (verticale su tablet/computer, orizzontale su telefono).
class ToolRail extends StatelessWidget {
  final EditorController ctrl;
  final bool vertical;
  final void Function(BrushCategory cat) onCategory;
  final VoidCallback onFill;
  final VoidCallback onSpiro;

  const ToolRail({
    super.key,
    required this.ctrl,
    required this.vertical,
    required this.onCategory,
    required this.onFill,
    required this.onSpiro,
  });

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      for (final cat in BrushCategory.values)
        _RailButton(
          icon: cat.icon,
          label: cat.label,
          selected: ctrl.tool == EditorTool.brush && ctrl.brush.category == cat,
          onTap: () => onCategory(cat),
        ),
      _RailButton(
        icon: Icons.format_color_fill,
        label: 'Secchiello',
        selected: ctrl.tool == EditorTool.fill,
        onTap: onFill,
      ),
      _RailButton(
        icon: Icons.colorize,
        label: 'Contagocce',
        selected: ctrl.tool == EditorTool.picker,
        onTap: () => ctrl.selectTool(EditorTool.picker),
      ),
      _RailButton(
        icon: Icons.cyclone,
        label: 'Spirografo',
        selected: ctrl.tool == EditorTool.spiro,
        onTap: onSpiro,
      ),
    ];
    final bg = Theme.of(context).colorScheme.surfaceContainerHighest;
    if (vertical) {
      return Container(
        width: 84,
        color: bg,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(children: items),
        ),
      );
    }
    return Container(
      height: 66,
      color: bg,
      child: ListView(scrollDirection: Axis.horizontal, children: items),
    );
  }
}

class _RailButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _RailButton({required this.icon, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 76,
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: selected ? cs.primaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(fontSize: 11, color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Selettore degli strumenti con anteprima del tratto

class BrushPickerPanel extends StatelessWidget {
  final EditorController ctrl;
  final BrushCategory category;
  final VoidCallback onClose;
  const BrushPickerPanel({super.key, required this.ctrl, required this.category, required this.onClose});

  @override
  Widget build(BuildContext context) {
    final list = brushesOf(category);
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 380, maxHeight: 520),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(category.icon),
              title: Text(category.label, style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: IconButton(icon: const Icon(Icons.close), onPressed: onClose),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(8),
                children: [
                  for (final b in list)
                    _BrushTile(
                      preset: b,
                      ctrl: ctrl,
                      selected: ctrl.brush.id == b.id,
                      onTap: () {
                        ctrl.selectBrush(b);
                        onClose();
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrushTile extends StatelessWidget {
  final BrushPreset preset;
  final EditorController ctrl;
  final bool selected;
  final VoidCallback onTap;
  const _BrushTile({required this.preset, required this.ctrl, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? cs.primary : Colors.black12, width: selected ? 2.5 : 1),
          color: Colors.white,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 210,
              height: 52,
              child: CustomPaint(
                painter: BrushPreviewPainter(
                  preset: preset,
                  color: preset.eraser ? const Color(0xFF9E9E9E) : ctrl.color,
                  textures: ctrl.app.textures,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(preset.name, style: const TextStyle(fontSize: 13))),
          ],
        ),
      ),
    );
  }
}

class BrushPreviewPainter extends CustomPainter {
  final BrushPreset preset;
  final Color color;
  final BrushTextures textures;
  final double? sizeOverride;
  BrushPreviewPainter({required this.preset, required this.color, required this.textures, this.sizeOverride});

  @override
  void paint(Canvas canvas, Size size) {
    final sz = sizeOverride ?? math.min(preset.size, size.height * 0.45).toDouble();
    if (preset.eraser) {
      // Mostra la gomma che cancella una fascia colorata.
      canvas.saveLayer(Offset.zero & size, Paint());
      canvas.drawRect(Rect.fromLTWH(0, size.height * 0.25, size.width, size.height * 0.5),
          Paint()..color = const Color(0xFF90CAF9));
    }
    final s = Stroke(brush: preset, color: color, size: math.max(1.0, sz), opacity: preset.opacity, seed: 42);
    final n = 40;
    for (var i = 0; i <= n; i++) {
      final t = i / n;
      final x = 10 + t * (size.width - 20);
      final y = size.height / 2 + math.sin(t * math.pi * 2) * size.height * 0.22;
      final p = math.sin(t * math.pi).clamp(0.15, 1.0);
      s.add(StrokePoint(x, y, p));
    }
    drawStroke(canvas, s, textures);
    if (preset.eraser) canvas.restore();
  }

  @override
  bool shouldRepaint(covariant BrushPreviewPainter old) =>
      old.preset.id != preset.id || old.color != color || old.sizeOverride != sizeOverride;
}

// ---------------------------------------------------------------------------
// Dimensione e opacità

double _toSlider(double v, double mn, double mx) => (math.log(v / mn) / math.log(mx / mn)).clamp(0.0, 1.0);
double _fromSlider(double t, double mn, double mx) => (mn * math.pow(mx / mn, t)).toDouble();

class SizeOpacityControls extends StatelessWidget {
  final EditorController ctrl;
  final bool compact;
  const SizeOpacityControls({super.key, required this.ctrl, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final b = ctrl.brush;
    final sizeLabel = ctrl.size >= 10 ? ctrl.size.round().toString() : ctrl.size.toStringAsFixed(1);
    final style = Theme.of(context).textTheme.labelMedium;
    final sizeSlider = Slider(
      value: _toSlider(ctrl.size, b.minSize, b.maxSize),
      onChanged: (t) => ctrl.size = _fromSlider(t, b.minSize, b.maxSize),
    );
    final opSlider = Slider(
      value: ctrl.opacity.clamp(0.02, 1.0),
      min: 0.02,
      max: 1,
      onChanged: (v) => ctrl.opacity = v,
    );
    if (compact) {
      return Row(
        children: [
          const Icon(Icons.line_weight, size: 18),
          Expanded(child: sizeSlider),
          const Icon(Icons.opacity, size: 18),
          Expanded(child: opSlider),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 12, top: 4),
          child: Text('Dimensione: $sizeLabel px', style: style),
        ),
        sizeSlider,
        Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Text('Opacità: ${(ctrl.opacity * 100).round()}%', style: style),
        ),
        opSlider,
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Pannello laterale (colore, strumento, tavolozze)

class SidePanel extends StatelessWidget {
  final EditorController ctrl;
  const SidePanel({super.key, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      color: cs.surfaceContainerLow,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () async {
                    final c = await showHsvPicker(context, ctrl.color);
                    if (c != null) ctrl.setColor(c);
                  },
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: ctrl.color,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.black26),
                    ),
                    child: const Icon(Icons.tune, color: Colors.white70, size: 18),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ctrl.tool == EditorTool.fill
                            ? 'Secchiello'
                            : ctrl.tool == EditorTool.picker
                                ? 'Contagocce'
                                : ctrl.brush.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      TextButton.icon(
                        style: TextButton.styleFrom(padding: EdgeInsets.zero, visualDensity: VisualDensity.compact),
                        onPressed: () async {
                          final c = await showHsvPicker(context, ctrl.color);
                          if (c != null) ctrl.setColor(c);
                        },
                        icon: const Icon(Icons.palette_outlined, size: 18),
                        label: const Text('Altri colori'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (ctrl.tool == EditorTool.brush || ctrl.tool == EditorTool.spiro) ...[
            SizedBox(
              height: 46,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: CustomPaint(
                  size: const Size(double.infinity, 46),
                  painter: BrushPreviewPainter(
                    preset: ctrl.brush,
                    color: ctrl.brush.eraser ? const Color(0xFF9E9E9E) : ctrl.color,
                    textures: ctrl.app.textures,
                    sizeOverride: math.min(ctrl.size, 20.0),
                  ),
                ),
              ),
            ),
            SizeOpacityControls(ctrl: ctrl),
          ],
          const Divider(height: 1),
          Expanded(
            child: PaletteView(
              current: ctrl.color,
              recent: ctrl.recent,
              onPick: ctrl.setColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Opzioni del secchiello

class FillOptionsPanel extends StatelessWidget {
  final EditorController ctrl;
  final VoidCallback onClose;
  const FillOptionsPanel({super.key, required this.ctrl, required this.onClose});

  @override
  Widget build(BuildContext context) {
    final st = ctrl.app.settings;
    final hasLines = ctrl.doc.hasLineRegions;
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 340,
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.format_color_fill),
              const SizedBox(width: 8),
              const Expanded(child: Text('Secchiello', style: TextStyle(fontWeight: FontWeight.w600))),
              IconButton(onPressed: onClose, icon: const Icon(Icons.close)),
            ]),
            SegmentedButton<FillStyle>(
              segments: const [
                ButtonSegment(value: FillStyle.solid, label: Text('Pieno')),
                ButtonSegment(value: FillStyle.texture, label: Text('Pastello')),
                ButtonSegment(value: FillStyle.gradient, label: Text('Sfumato')),
              ],
              selected: {ctrl.fillStyle},
              onSelectionChanged: (s) => ctrl.setFillStyle(s.first),
            ),
            const SizedBox(height: 8),
            Text(
              hasLines
                  ? 'Riempie la zona delimitata dalle linee del disegno.'
                  : 'Riempie l\'area di colore simile a quella toccata.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (hasLines) ...[
              _LabeledSlider(
                label: 'Sensibilità linee',
                value: st.lineThreshold.toDouble(),
                min: 60,
                max: 240,
                display: '${st.lineThreshold}',
                onChanged: (v) {
                  st.lineThreshold = v.round();
                  ctrl.settingsChanged();
                },
                onChangeEnd: (_) => st.save(),
              ),
              _LabeledSlider(
                label: 'Chiudi aperture',
                value: st.gapClose.toDouble(),
                min: 0,
                max: 6,
                divisions: 6,
                display: '${st.gapClose} px',
                onChanged: (v) {
                  st.gapClose = v.round();
                  ctrl.settingsChanged();
                },
                onChangeEnd: (_) => st.save(),
              ),
            ] else
              _LabeledSlider(
                label: 'Tolleranza colore',
                value: st.fillTolerance.toDouble(),
                min: 0,
                max: 160,
                display: '${st.fillTolerance}',
                onChanged: (v) {
                  st.fillTolerance = v.round();
                  ctrl.settingsChanged();
                },
                onChangeEnd: (_) => st.save(),
              ),
          ],
        ),
      ),
    );
  }
}

class _LabeledSlider extends StatelessWidget {
  final String label;
  final String display;
  final double value, min, max;
  final int? divisions;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;
  const _LabeledSlider({
    required this.label,
    required this.display,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
    this.onChangeEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text('$label: $display', style: Theme.of(context).textTheme.labelMedium),
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
          onChangeEnd: onChangeEnd,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Pannello dello Spirografo

class SpiroPanel extends StatelessWidget {
  final EditorController ctrl;
  final bool compact;
  const SpiroPanel({super.key, required this.ctrl, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final rig = ctrl.spiro;
    final holes = rig.holes;
    final cs = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelMedium;
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: compact ? double.infinity : 360,
        constraints: BoxConstraints(maxHeight: compact ? 330 : 560),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(Icons.cyclone, color: cs.primary),
                const SizedBox(width: 8),
                const Expanded(child: Text('Spirografo', style: TextStyle(fontWeight: FontWeight.w600))),
                Text('${rig.lobes} petali · ${rig.laps} giri', style: labelStyle),
              ]),
              const SizedBox(height: 6),
              Text('Pezzo fisso', style: labelStyle),
              DropdownButton<int>(
                isExpanded: true,
                value: rig.fixedIndex,
                items: [
                  for (var i = 0; i < kFixedPieces.length; i++)
                    DropdownMenuItem(
                      value: i,
                      child: Text('${kFixedPieces[i].name}  ·  ${kFixedPieces[i].group}',
                          overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  ctrl.stopSpiroAnim();
                  rig.fixedIndex = v;
                  rig.s = 0;
                  ctrl.spiroChanged();
                },
              ),
              Text('Ruota che gira', style: labelStyle),
              const SizedBox(height: 4),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final t in kWheelTeeth)
                    ChoiceChip(
                      label: Text('$t'),
                      visualDensity: VisualDensity.compact,
                      selected: rig.wheelTeeth == t,
                      onSelected: rig.wheelFits(t)
                          ? (_) {
                              ctrl.stopSpiroAnim();
                              rig.wheelTeeth = t;
                              ctrl.spiroChanged();
                            }
                          : null,
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text('Foro della penna: ${rig.hole + 1} di ${holes.length} (1 = vicino al bordo)', style: labelStyle),
              Slider(
                value: rig.hole.clamp(0, holes.length - 1).toDouble(),
                min: 0,
                max: math.max(1, holes.length - 1).toDouble(),
                divisions: math.max(1, holes.length - 1),
                onChanged: (v) {
                  rig.hole = v.round();
                  ctrl.spiroChanged();
                },
              ),
              Text('Grandezza: ${(rig.pitch * 10).round() / 10} px per dente', style: labelStyle),
              Slider(
                value: rig.pitch.clamp(4.0, 80.0),
                min: 4,
                max: 80,
                onChanged: (v) {
                  rig.pitch = v;
                  ctrl.spiroChanged();
                },
              ),
              if (rig.fixed.shape != SpiroShape.circle) ...[
                Text('Rotazione del pezzo: ${(rig.rotation * 180 / math.pi).round()}°', style: labelStyle),
                Slider(
                  value: rig.rotation,
                  min: 0,
                  max: math.pi * 2,
                  onChanged: (v) {
                    rig.rotation = v;
                    ctrl.spiroChanged();
                  },
                ),
              ],
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  FilledButton.icon(
                    onPressed: ctrl.spiroAnimating ? ctrl.stopSpiroAnim : () => ctrl.spiroDrawAll(),
                    icon: Icon(ctrl.spiroAnimating ? Icons.stop : Icons.play_arrow),
                    label: Text(ctrl.spiroAnimating ? 'Ferma' : 'Disegna tutto'),
                  ),
                  OutlinedButton.icon(
                    onPressed: ctrl.spiroAnimating ? null : () => ctrl.spiroDrawAll(instant: true),
                    icon: const Icon(Icons.bolt),
                    label: const Text('Subito'),
                  ),
                  OutlinedButton(
                    onPressed: () => ctrl.spiroSkipTeeth(-1),
                    child: const Text('−1 dente'),
                  ),
                  OutlinedButton(
                    onPressed: () => ctrl.spiroSkipTeeth(1),
                    child: const Text('+1 dente'),
                  ),
                  FilterChip(
                    label: const Text('Sposta pezzo'),
                    avatar: const Icon(Icons.open_with, size: 18),
                    selected: ctrl.spiroMoveMode,
                    onSelected: (_) => ctrl.toggleSpiroMove(),
                  ),
                  FilterChip(
                    label: const Text('Mostra guide'),
                    selected: ctrl.spiroGuideVisible,
                    onSelected: (v) {
                      ctrl.spiroGuideVisible = v;
                      ctrl.spiroChanged();
                    },
                  ),
                  TextButton(onPressed: ctrl.spiroCenterOnPage, child: const Text('Centra')),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Trascina attorno al pezzo per far girare la ruota a mano. '
                'Penna e colore sono quelli scelti negli strumenti. '
                '«±1 dente» sposta la ruota senza disegnare, per figure sfalsate.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
