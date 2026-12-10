import 'package:flutter/material.dart';

import '../engine/selection.dart';
import 'editor_controller.dart';
import 'theme.dart';

/// Barra della selezione: forma della selezione, poi le trasformazioni.
class SelectBar extends StatelessWidget {
  final EditorController ctrl;
  final bool compact;
  const SelectBar({super.key, required this.ctrl, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final f = ctrl.floating;
    final children = f == null
        ? <Widget>[
            SegmentedButton<SelectShape>(
              showSelectedIcon: false,
              style: const ButtonStyle(visualDensity: VisualDensity.compact),
              segments: const [
                ButtonSegment(value: SelectShape.rettangolo, icon: Icon(Icons.highlight_alt_rounded, size: 18), label: Text('Rettangolo')),
                ButtonSegment(value: SelectShape.lazo, icon: Icon(Icons.gesture_rounded, size: 18), label: Text('Lazo')),
              ],
              selected: {ctrl.selectShape},
              onSelectionChanged: (s) => ctrl.setSelectShape(s.first),
            ),
            if (!compact) ...[
              const SizedBox(width: 12),
              Flexible(
                child: Text('Trascinare sul disegno per scegliere la parte da spostare.',
                    style: Studio.body.copyWith(color: Studio.textDim, fontSize: 12.5), overflow: TextOverflow.ellipsis),
              ),
              const SizedBox(width: 6),
            ],
          ]
        : <Widget>[
            StudioIconButton(icon: Icons.copy_rounded, tooltip: 'Duplica', onPressed: ctrl.duplicateSelection),
            StudioIconButton(icon: Icons.flip_rounded, tooltip: 'Rifletti in orizzontale', onPressed: ctrl.flipSelection),
            StudioIconButton(
              icon: Icons.flip_camera_android_rounded,
              tooltip: 'Rifletti in verticale',
              onPressed: () => ctrl.flipSelection(vertical: true),
            ),
            StudioIconButton(icon: Icons.rotate_90_degrees_cw_rounded, tooltip: 'Ruota di 90°', onPressed: ctrl.rotateSelection90),
            StudioIconButton(icon: Icons.delete_outline_rounded, tooltip: 'Elimina la parte selezionata', onPressed: ctrl.deleteSelection),
            Container(width: 1, height: 26, margin: const EdgeInsets.symmetric(horizontal: 6), color: Studio.ink(0.15)),
            StudioIconButton(icon: Icons.close_rounded, tooltip: 'Annulla lo spostamento', onPressed: ctrl.cancelSelection),
            const SizedBox(width: 2),
            FilledButton.icon(
              onPressed: ctrl.commitSelection,
              icon: const Icon(Icons.check_rounded, size: 18),
              label: const Text('Fatto'),
              style: FilledButton.styleFrom(visualDensity: VisualDensity.compact),
            ),
            const SizedBox(width: 4),
          ];
    return StudioPanel(
      radius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}
