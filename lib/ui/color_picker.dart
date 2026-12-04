import 'package:flutter/material.dart';

/// Tavolozze predefinite.
class PaletteGroup {
  final String name;
  final List<int> colors;
  const PaletteGroup(this.name, this.colors);
}

List<int> _shades(double hue, {double sat = 0.85}) {
  // dal chiaro allo scuro
  const lights = [0.88, 0.76, 0.64, 0.52, 0.42, 0.32, 0.22];
  return [for (final l in lights) HSLColor.fromAHSL(1, hue, sat, l).toColor().toARGB32()];
}

final List<PaletteGroup> kPalettes = [
  PaletteGroup('Arcobaleno', [
    for (final h in [0.0, 15, 28, 40, 52, 65, 85, 120, 150, 175, 195, 210, 230, 255, 275, 295, 320, 340])
      HSLColor.fromAHSL(1, h.toDouble(), 0.85, 0.52).toColor().toARGB32(),
  ]),
  PaletteGroup('Rossi e rosa', [..._shades(355), ..._shades(330, sat: 0.7)]),
  PaletteGroup('Arancioni e gialli', [..._shades(25), ..._shades(48, sat: 0.95)]),
  PaletteGroup('Verdi', [..._shades(100, sat: 0.6), ..._shades(150, sat: 0.6)]),
  PaletteGroup('Azzurri e blu', [..._shades(195, sat: 0.8), ..._shades(225, sat: 0.75)]),
  PaletteGroup('Viola', [..._shades(270, sat: 0.6), ..._shades(295, sat: 0.55)]),
  const PaletteGroup('Pelle', [
    0xFFFFE0CC, 0xFFF9D2B4, 0xFFF1C27D, 0xFFE0AC69, 0xFFD39B6A, 0xFFC68642,
    0xFFA9714B, 0xFF8D5524, 0xFF6F4625, 0xFF5A3A22, 0xFF3F2A1D, 0xFF2D1E16,
  ]),
  const PaletteGroup('Terre e legni', [
    0xFFF5DEB3, 0xFFDEB887, 0xFFD2B48C, 0xFFC19A6B, 0xFFA0522D, 0xFF8B4513,
    0xFF6B4226, 0xFF7B3F00, 0xFF5C4033, 0xFF826644, 0xFF996515, 0xFF483C32,
  ]),
  const PaletteGroup('Pastello', [
    0xFFFFD1DC, 0xFFFFE4B5, 0xFFFFFACD, 0xFFE0FFD1, 0xFFC1F0E5, 0xFFC9E4FF,
    0xFFD7CCFF, 0xFFF3D1FF, 0xFFFFDAC1, 0xFFE2F0CB, 0xFFB5EAD7, 0xFFC7CEEA,
  ]),
  const PaletteGroup('Neon', [
    0xFFFF073A, 0xFFFF5F1F, 0xFFFFF01F, 0xFF39FF14, 0xFF0FF0FC, 0xFF1F51FF,
    0xFFBC13FE, 0xFFFF10F0, 0xFFCCFF00, 0xFF00FF9F,
  ]),
  const PaletteGroup('Metallici', [
    0xFFD4AF37, 0xFFFFD700, 0xFFC0C0C0, 0xFFB87333, 0xFFCD7F32, 0xFFE5E4E2, 0xFF8C7853, 0xFF71706E,
  ]),
  const PaletteGroup('Grigi', [
    0xFFFFFFFF, 0xFFF2F2F2, 0xFFDDDDDD, 0xFFC4C4C4, 0xFFA8A8A8, 0xFF8C8C8C,
    0xFF707070, 0xFF555555, 0xFF3A3A3A, 0xFF242424, 0xFF111111, 0xFF000000,
  ]),
];

class ColorSwatchButton extends StatelessWidget {
  final Color color;
  final bool selected;
  final double size;
  final VoidCallback onTap;
  const ColorSwatchButton({
    super.key,
    required this.color,
    required this.onTap,
    this.selected = false,
    this.size = 28,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? Theme.of(context).colorScheme.primary : Colors.black26,
            width: selected ? 3 : 1,
          ),
        ),
      ),
    );
  }
}

/// Elenco delle tavolozze (scorrevole).
class PaletteView extends StatelessWidget {
  final Color current;
  final List<Color> recent;
  final ValueChanged<Color> onPick;
  final double swatch;
  const PaletteView({
    super.key,
    required this.current,
    required this.recent,
    required this.onPick,
    this.swatch = 26,
  });

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium;
    final cur = current.toARGB32();
    return ListView(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 16),
      children: [
        if (recent.isNotEmpty) ...[
          Padding(padding: const EdgeInsets.only(top: 6, bottom: 2), child: Text('Recenti', style: style)),
          Wrap(children: [
            for (final c in recent)
              ColorSwatchButton(color: c, size: swatch, selected: c.toARGB32() == cur, onTap: () => onPick(c)),
          ]),
        ],
        for (final g in kPalettes) ...[
          Padding(padding: const EdgeInsets.only(top: 8, bottom: 2), child: Text(g.name, style: style)),
          Wrap(children: [
            for (final v in g.colors)
              ColorSwatchButton(color: Color(v), size: swatch, selected: v == cur, onTap: () => onPick(Color(v))),
          ]),
        ],
      ],
    );
  }
}

Future<Color?> showHsvPicker(BuildContext context, Color initial) {
  var picked = initial;
  return showDialog<Color>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Scegli un colore'),
      content: SingleChildScrollView(
        child: HsvPicker(initial: initial, onChanged: (c) => picked = c),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annulla')),
        FilledButton(onPressed: () => Navigator.pop(ctx, picked), child: const Text('Usa')),
      ],
    ),
  );
}

class HsvPicker extends StatefulWidget {
  final Color initial;
  final ValueChanged<Color> onChanged;
  const HsvPicker({super.key, required this.initial, required this.onChanged});

  @override
  State<HsvPicker> createState() => _HsvPickerState();
}

class _HsvPickerState extends State<HsvPicker> {
  late HSVColor hsv;
  late TextEditingController hex;

  @override
  void initState() {
    super.initState();
    hsv = HSVColor.fromColor(widget.initial);
    hex = TextEditingController(text: _hexOf(widget.initial));
  }

  @override
  void dispose() {
    hex.dispose();
    super.dispose();
  }

  String _hexOf(Color c) => (c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase();

  void _set(HSVColor h, {bool updateHex = true}) {
    setState(() => hsv = h);
    final c = h.toColor();
    if (updateHex) hex.text = _hexOf(c);
    widget.onChanged(c);
  }

  void _sv(Offset p, Size s) {
    final sat = (p.dx / s.width).clamp(0.0, 1.0);
    final val = 1 - (p.dy / s.height).clamp(0.0, 1.0);
    _set(hsv.withSaturation(sat).withValue(val));
  }

  void _hue(Offset p, double w) {
    _set(hsv.withHue((p.dx / w).clamp(0.0, 1.0) * 359.9));
  }

  @override
  Widget build(BuildContext context) {
    const svSize = Size(280, 200);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onPanDown: (d) => _sv(d.localPosition, svSize),
          onPanUpdate: (d) => _sv(d.localPosition, svSize),
          child: CustomPaint(size: svSize, painter: _SvPainter(hsv)),
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onPanDown: (d) => _hue(d.localPosition, svSize.width),
          onPanUpdate: (d) => _hue(d.localPosition, svSize.width),
          child: CustomPaint(size: Size(svSize.width, 26), painter: _HuePainter(hsv.hue)),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: hsv.toColor(),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.black26),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 140,
              child: TextField(
                controller: hex,
                decoration: const InputDecoration(prefixText: '#', labelText: 'Esadecimale'),
                onSubmitted: (t) {
                  final v = int.tryParse(t.replaceAll('#', ''), radix: 16);
                  if (v != null) _set(HSVColor.fromColor(Color(0xFF000000 | v)), updateHex: false);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SvPainter extends CustomPainter {
  final HSVColor hsv;
  _SvPainter(this.hsv);

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    final rr = RRect.fromRectAndRadius(r, const Radius.circular(8));
    canvas.save();
    canvas.clipRRect(rr);
    final pure = HSVColor.fromAHSV(1, hsv.hue, 1, 1).toColor();
    canvas.drawRect(r, Paint()..shader = LinearGradient(colors: [Colors.white, pure]).createShader(r));
    canvas.drawRect(
      r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Color(0xFF000000)],
        ).createShader(r),
    );
    canvas.restore();
    final p = Offset(hsv.saturation * size.width, (1 - hsv.value) * size.height);
    canvas.drawCircle(p, 9, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Colors.white);
    canvas.drawCircle(p, 9, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.black54);
  }

  @override
  bool shouldRepaint(covariant _SvPainter old) => old.hsv != hsv;
}

class _HuePainter extends CustomPainter {
  final double hue;
  _HuePainter(this.hue);

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    final colors = [for (var i = 0; i <= 6; i++) HSVColor.fromAHSV(1, i * 60.0 % 360, 1, 1).toColor()];
    colors[6] = colors[0];
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(13)),
      Paint()..shader = LinearGradient(colors: colors).createShader(r),
    );
    final x = hue / 360 * size.width;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, size.height / 2), width: 10, height: size.height + 6),
          const Radius.circular(4)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _HuePainter old) => old.hue != hue;
}
