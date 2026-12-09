import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../engine/spiro.dart';
import 'editor_controller.dart';
import 'theme.dart';

/// Chiede conferma prima di un'eliminazione.
Future<bool> _confirm(BuildContext context, String title, String text) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: Text(text),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Annulla')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFFC62828)),
          onPressed: () => Navigator.pop(c, true),
          child: const Text('Elimina'),
        ),
      ],
    ),
  );
  return ok == true;
}

String _mm(int teeth) => '${spiroDiameterMm(teeth).toStringAsFixed(0)} mm';

/// Finestra «Ruote e anelli personalizzati».
Future<void> showSpiroCustomDialog(BuildContext context, EditorController ctrl) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(builder: (ctx, setS) {
      final wheels = ctrl.customWheels, rings = ctrl.customRings;
      Widget section(String title, IconData icon, List<Widget> rows, String empty) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(icon, size: 18, color: Studio.accent),
                const SizedBox(width: 6),
                Text(title, style: Studio.label),
              ]),
              const SizedBox(height: 6),
              if (rows.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(empty, style: const TextStyle(color: Studio.textDim, fontSize: 13)),
                ),
              ...rows,
            ],
          );
      return AlertDialog(
        title: const Text('Ruote e anelli personalizzati'),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text(
                'I pezzi creati qui restano separati da quelli originali: le ruote compaiono nel menu della ruota mobile '
                '(e tra i pezzi fissi), gli anelli nel gruppo «Personalizzati» dei pezzi fissi.',
                style: TextStyle(color: Studio.textDim, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 14),
              section('RUOTE', Icons.settings_rounded, [
                for (var i = 0; i < wheels.length; i++)
                  _Row(
                    preview: _WheelPreview(teeth: wheels[i].teeth, holes: wheels[i].holes),
                    title: wheels[i].name,
                    subtitle: '${wheels[i].teeth} denti · ${_mm(wheels[i].teeth)} · ${wheels[i].holes} fori',
                    onUse: () {
                      ctrl.useCustomWheel(wheels[i]);
                      Navigator.pop(ctx);
                    },
                    onDelete: () async {
                      if (await _confirm(ctx, 'Eliminare la ruota?', 'Sei sicuro di voler eliminare «${wheels[i].name}»?')) {
                        ctrl.removeCustomWheel(i);
                        setS(() {});
                      }
                    },
                  ),
              ], 'Nessuna ruota personalizzata.'),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final w = await _editWheel(ctx, ctrl);
                    if (w != null) {
                      ctrl.addCustomWheel(w);
                      setS(() {});
                    }
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Nuova ruota'),
                ),
              ),
              const SizedBox(height: 18),
              section('ANELLI', Icons.radio_button_unchecked_rounded, [
                for (var i = 0; i < rings.length; i++)
                  _Row(
                    preview: _RingPreview(inner: rings[i].inner, outer: rings[i].outer),
                    title: rings[i].name,
                    subtitle: 'interno ${rings[i].inner} denti (${_mm(rings[i].inner)})'
                        '${rings[i].outer > 0 ? ' · esterno ${rings[i].outer} (${_mm(rings[i].outer)})' : ''}',
                    onDelete: () async {
                      if (await _confirm(ctx, 'Eliminare l\'anello?', 'Sei sicuro di voler eliminare «${rings[i].name}»?')) {
                        ctrl.removeCustomRing(i);
                        setS(() {});
                      }
                    },
                  ),
              ], 'Nessun anello personalizzato.'),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final r = await _editRing(ctx);
                    if (r != null) {
                      ctrl.addCustomRing(r);
                      setS(() {});
                    }
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Nuovo anello'),
                ),
              ),
            ]),
          ),
        ),
        actions: [
          if (wheels.isNotEmpty || rings.isNotEmpty)
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: const Color(0xFFE57373)),
              onPressed: () async {
                if (await _confirm(ctx, 'Eliminare tutto?',
                    'Sei sicuro di voler eliminare tutte le ruote e tutti gli anelli personalizzati? '
                        'Quelli originali restano. L\'operazione non si può annullare.')) {
                  ctrl.clearCustomSpiro();
                  setS(() {});
                }
              },
              icon: const Icon(Icons.delete_sweep_rounded),
              label: const Text('Elimina tutti'),
            ),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Chiudi')),
        ],
      );
    }),
  );
}

class _Row extends StatelessWidget {
  final Widget preview;
  final String title, subtitle;
  final VoidCallback? onUse;
  final VoidCallback onDelete;
  const _Row({required this.preview, required this.title, required this.subtitle, this.onUse, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: const Color(0x10FFFFFF), borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        SizedBox(width: 44, height: 44, child: preview),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: Studio.text, fontWeight: FontWeight.w600)),
            Text(subtitle, style: const TextStyle(color: Studio.textDim, fontSize: 12)),
          ]),
        ),
        if (onUse != null) TextButton(onPressed: onUse, child: const Text('Usa')),
        IconButton(
          tooltip: 'Elimina',
          icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFE57373)),
          onPressed: onDelete,
        ),
      ]),
    );
  }
}

/// Campo numerico con cursore e pulsanti − / +.
class _NumField extends StatelessWidget {
  final String label;
  final int value, min, max;
  final String? extra;
  final ValueChanged<int> onChanged;
  const _NumField({required this.label, required this.value, required this.min, required this.max, this.extra, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(min, max);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text(label.toUpperCase(), style: Studio.label),
        const Spacer(),
        if (extra != null) Text(extra!, style: const TextStyle(color: Studio.textDim, fontSize: 12)),
      ]),
      Row(children: [
        IconButton(icon: const Icon(Icons.remove_rounded), onPressed: v > min ? () => onChanged(v - 1) : null),
        Expanded(
          child: Slider(
            value: v.toDouble(),
            min: min.toDouble(),
            max: math.max(min + 1, max).toDouble(),
            onChanged: (d) => onChanged(d.round()),
          ),
        ),
        IconButton(icon: const Icon(Icons.add_rounded), onPressed: v < max ? () => onChanged(v + 1) : null),
        SizedBox(width: 40, child: Text('$v', textAlign: TextAlign.right, style: Studio.body)),
      ]),
    ]);
  }
}

Future<CustomWheel?> _editWheel(BuildContext context, EditorController ctrl) {
  final name = TextEditingController(text: 'Ruota ${ctrl.customWheels.length + 1}');
  var teeth = 46;
  var holes = spiroDefaultHoles(teeth);
  return showDialog<CustomWheel>(
    context: context,
    builder: (ctx) => StatefulBuilder(builder: (ctx, setS) {
      final maxH = spiroMaxHoles(teeth);
      holes = holes.clamp(1, maxH);
      final diam = spiroDiameterMm(teeth);
      return AlertDialog(
        title: const Text('Nuova ruota'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(width: 150, height: 150, child: _WheelPreview(teeth: teeth, holes: holes)),
              const SizedBox(height: 8),
              TextField(controller: name, decoration: const InputDecoration(labelText: 'Nome')),
              const SizedBox(height: 12),
              _NumField(
                label: 'Denti',
                value: teeth,
                min: 12,
                max: 160,
                onChanged: (v) => setS(() => teeth = v),
              ),
              _NumField(
                label: 'Diametro (mm)',
                value: diam.round(),
                min: spiroDiameterMm(12).ceil(),
                max: spiroDiameterMm(160).floor(),
                extra: 'circa ${kMmPerTooth.toStringAsFixed(1)} mm per dente',
                onChanged: (v) => setS(() => teeth = spiroTeethForDiameter(v.toDouble()).clamp(12, 160)),
              ),
              _NumField(
                label: 'Fori',
                value: holes,
                min: 1,
                max: maxH,
                extra: 'massimo $maxH',
                onChanged: (v) => setS(() => holes = v),
              ),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annulla')),
          FilledButton(
            onPressed: () {
              final n = name.text.trim().isEmpty ? 'Ruota $teeth' : name.text.trim();
              Navigator.pop(ctx, CustomWheel(n, teeth, holes));
            },
            child: const Text('Salva'),
          ),
        ],
      );
    }),
  );
}

Future<CustomRing?> _editRing(BuildContext context) {
  final name = TextEditingController(text: 'Anello personale');
  var inner = 120;
  var outer = 170;
  var hasOuter = true;
  return showDialog<CustomRing>(
    context: context,
    builder: (ctx) => StatefulBuilder(builder: (ctx, setS) {
      final minOuter = inner + 20;
      if (outer < minOuter) outer = minOuter;
      return AlertDialog(
        title: const Text('Nuovo anello'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(width: 150, height: 150, child: _RingPreview(inner: inner, outer: hasOuter ? outer : 0)),
              const SizedBox(height: 8),
              TextField(controller: name, decoration: const InputDecoration(labelText: 'Nome')),
              const SizedBox(height: 12),
              _NumField(
                label: 'Denti interni',
                value: inner,
                min: 60,
                max: 240,
                extra: 'diametro ${_mm(inner)}',
                onChanged: (v) => setS(() => inner = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Dentatura esterna'),
                subtitle: const Text('Le ruote possono girare anche fuori dall\'anello'),
                value: hasOuter,
                onChanged: (v) => setS(() => hasOuter = v),
              ),
              if (hasOuter)
                _NumField(
                  label: 'Denti esterni',
                  value: outer,
                  min: minOuter,
                  max: 300,
                  extra: 'diametro ${_mm(outer)}',
                  onChanged: (v) => setS(() => outer = v),
                ),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annulla')),
          FilledButton(
            onPressed: () {
              final n = name.text.trim().isEmpty ? 'Anello $inner' : name.text.trim();
              Navigator.pop(ctx, CustomRing(n, inner, hasOuter ? outer : 0));
            },
            child: const Text('Salva'),
          ),
        ],
      );
    }),
  );
}

// ------------------------------------------------------------- anteprime

Path _gear(Offset c, double r, int teeth, double depth) {
  final p = Path();
  final n = teeth * 4;
  for (var i = 0; i <= n; i++) {
    final a = i / n * math.pi * 2;
    final rr = r + ((i % 4) < 2 ? depth / 2 : -depth / 2);
    final q = c + Offset(math.cos(a), math.sin(a)) * rr;
    i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
  }
  return p..close();
}

class _WheelPreview extends StatelessWidget {
  final int teeth, holes;
  const _WheelPreview({required this.teeth, required this.holes});
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _WheelPainter(teeth, holes));
}

class _WheelPainter extends CustomPainter {
  final int teeth, holes;
  _WheelPainter(this.teeth, this.holes);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 3;
    // a scala con il raggio della ruota più grande ammessa
    final rr = r * (0.35 + 0.65 * teeth / 160);
    final pitch = rr / (teeth / (2 * math.pi));
    canvas.drawPath(_gear(c, rr, teeth, math.max(1.0, pitch * 0.5)), Paint()..color = const Color(0x66FFB74D));
    canvas.drawPath(_gear(c, rr, teeth, math.max(1.0, pitch * 0.5)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = const Color(0xFFFFB74D));
    final rig = SpiroRig()
      ..wheelTeeth = teeth
      ..wheelHoles = holes;
    final ds = rig.holes;
    for (var i = 0; i < ds.length; i++) {
      final a = rig.holeAngle(i);
      canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * ds[i] * pitch, math.max(1.0, pitch * 0.22),
          Paint()..color = const Color(0xFF1C1B20));
    }
    canvas.drawCircle(c, math.max(1.5, pitch * 0.3), Paint()..color = const Color(0xFFFFB74D));
  }

  @override
  bool shouldRepaint(covariant _WheelPainter old) => old.teeth != teeth || old.holes != holes;
}

class _RingPreview extends StatelessWidget {
  final int inner, outer;
  const _RingPreview({required this.inner, required this.outer});
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _RingPainter(inner, outer));
}

class _RingPainter extends CustomPainter {
  final int inner, outer;
  _RingPainter(this.inner, this.outer);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final maxT = math.max(inner + 24, outer).toDouble();
    final k = (size.shortestSide / 2 - 3) / maxT;
    final ri = inner * k, ro = (outer > 0 ? outer : inner + 24) * k;
    final ring = Path.combine(
      PathOperation.difference,
      outer > 0 ? _gear(c, ro, outer, 2) : (Path()..addOval(Rect.fromCircle(center: c, radius: ro))),
      _gear(c, ri, inner, 2),
    );
    canvas.drawPath(ring, Paint()..color = const Color(0x664FC3F7));
    canvas.drawPath(
        ring,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0xFF4FC3F7));
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.inner != inner || old.outer != outer;
}
