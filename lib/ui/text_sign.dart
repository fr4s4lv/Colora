import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../engine/util.dart';
import 'theme.dart';

/// Stili di scrittura: caratteri di sistema (Apple e Windows), nessun font da scaricare.
enum Scrittura {
  calligrafia('Calligrafia', 'Snell Roundhand', ['Segoe Script', 'Gabriola', 'Zapfino', 'Apple Chancery'], FontWeight.w400, FontStyle.normal),
  amano('A mano', 'Bradley Hand', ['Ink Free', 'Segoe Print', 'Noteworthy', 'Marker Felt'], FontWeight.w400, FontStyle.normal),
  elegante('Elegante', 'Georgia', ['Palatino', 'Book Antiqua', 'Times New Roman', 'DejaVu Serif'], FontWeight.w400, FontStyle.italic),
  stampatello('Stampatello', 'Avenir Next', ['Segoe UI', 'Helvetica Neue', 'Arial'], FontWeight.w700, FontStyle.normal),
  macchina('Macchina da scrivere', 'American Typewriter', ['Courier New', 'Courier', 'DejaVu Sans Mono'], FontWeight.w400, FontStyle.normal);

  final String label, family;
  final List<String> fallback;
  final FontWeight weight;
  final FontStyle style;
  const Scrittura(this.label, this.family, this.fallback, this.weight, this.style);

  TextStyle textStyle(double size, Color color) => TextStyle(
        fontFamily: family,
        fontFamilyFallback: fallback,
        fontSize: size,
        fontWeight: weight,
        fontStyle: style,
        color: color,
        height: 1.15,
      );
}

class TestoSpec {
  final String text;
  final Scrittura scrittura;
  final double size; // frazione della larghezza del disegno
  final TextAlign align;
  const TestoSpec(this.text, this.scrittura, this.size, this.align);
}

/// Immagine trasparente con il testo, a misura del disegno.
Future<ui.Image> renderTesto(TestoSpec s, Color color, int docWidth) async {
  final px = math.max(12.0, s.size * docWidth);
  final tp = TextPainter(
    text: TextSpan(text: s.text, style: s.scrittura.textStyle(px, color)),
    textAlign: s.align,
    textDirection: TextDirection.ltr,
    textWidthBasis: TextWidthBasis.longestLine,
  )..layout(maxWidth: docWidth * 0.95);
  final pad = (px * 0.35).ceil();
  final w = tp.width.ceil() + pad * 2, h = tp.height.ceil() + pad * 2;
  return renderImage(w, h, (c) => tp.paint(c, Offset(pad.toDouble(), pad.toDouble())));
}

Future<TestoSpec?> showTestoDialog(BuildContext context, Color color) {
  final ctl = TextEditingController();
  var scr = Scrittura.calligrafia;
  var size = 0.08;
  var align = TextAlign.center;
  return showDialog<TestoSpec>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => AlertDialog(
        title: const Text('Aggiungi un testo'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              TextField(
                controller: ctl,
                autofocus: true,
                minLines: 1,
                maxLines: 4,
                decoration: const InputDecoration(hintText: 'Scrivere qui (titolo, dedica, data…)'),
                onChanged: (_) => set(() {}),
              ),
              const SizedBox(height: 14),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final s in Scrittura.values)
                  ChoiceChip(
                    label: Text(s.label, style: s.textStyle(15, Studio.text)),
                    selected: s == scr,
                    showCheckmark: false,
                    onSelected: (_) => set(() => scr = s),
                  ),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Text('Grandezza', style: Studio.body),
                Expanded(
                  child: Slider(value: size, min: 0.02, max: 0.25, onChanged: (v) => set(() => size = v)),
                ),
                SegmentedButton<TextAlign>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(visualDensity: VisualDensity.compact),
                  segments: const [
                    ButtonSegment(value: TextAlign.left, icon: Icon(Icons.format_align_left_rounded, size: 18)),
                    ButtonSegment(value: TextAlign.center, icon: Icon(Icons.format_align_center_rounded, size: 18)),
                    ButtonSegment(value: TextAlign.right, icon: Icon(Icons.format_align_right_rounded, size: 18)),
                  ],
                  selected: {align},
                  onSelectionChanged: (v) => set(() => align = v.first),
                ),
              ]),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 70),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Studio.paper, borderRadius: BorderRadius.circular(12)),
                child: Text(ctl.text.isEmpty ? 'Anteprima' : ctl.text,
                    textAlign: align,
                    style: scr.textStyle(14 + size * 120, ctl.text.isEmpty ? color.withValues(alpha: 0.35) : color)),
              ),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annulla')),
          FilledButton(
            onPressed: ctl.text.trim().isEmpty ? null : () => Navigator.pop(ctx, TestoSpec(ctl.text.trim(), scr, size, align)),
            child: const Text('Aggiungi'),
          ),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Firma

File firmaFile(Directory root) => File('${root.path}/firma.png');

/// Firma salvata, colorata con [color] e portata a ~[width] punti del disegno.
Future<ui.Image?> loadFirma(Directory root, Color color, double width) async {
  final f = firmaFile(root);
  if (!await f.exists()) return null;
  final src = await decodeImageBytes(await f.readAsBytes());
  final s = width / src.width;
  final w = math.max(1, (src.width * s).round()), h = math.max(1, (src.height * s).round());
  final out = await renderImage(w, h, (c) {
    c.scale(s);
    c.drawImage(
        src,
        Offset.zero,
        Paint()
          ..filterQuality = FilterQuality.high
          ..colorFilter = ColorFilter.mode(color, BlendMode.srcIn));
  });
  src.dispose();
  return out;
}

/// Riquadro per firmare con dito, penna o mouse. Restituisce true se la firma è stata salvata.
Future<bool> showFirmaPad(BuildContext context, Directory root) async {
  final strokes = <List<Offset>>[];
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => AlertDialog(
        title: const Text('La tua firma'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Firmare nel riquadro: verrà ricordata e si potrà apporre su ogni disegno.',
              style: Studio.body.copyWith(color: Studio.textDim)),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 460,
              height: 200,
              color: Studio.paper,
              child: GestureDetector(
                onPanStart: (d) => set(() => strokes.add([d.localPosition])),
                onPanUpdate: (d) => set(() => strokes.last.add(d.localPosition)),
                child: CustomPaint(painter: _FirmaPainter(strokes), size: const Size(460, 200)),
              ),
            ),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => set(strokes.clear), child: const Text('Ricomincia')),
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annulla')),
          FilledButton(
            onPressed: strokes.isEmpty ? null : () => Navigator.pop(ctx, true),
            child: const Text('Salva la firma'),
          ),
        ],
      ),
    ),
  );
  if (ok != true || strokes.isEmpty) return false;
  // ritaglia attorno all'inchiostro, a risoluzione tripla
  var r = Rect.zero;
  for (final s in strokes) {
    for (final p in s) {
      r = r == Rect.zero ? Rect.fromCenter(center: p, width: 1, height: 1) : r.expandToInclude(Rect.fromCenter(center: p, width: 1, height: 1));
    }
  }
  r = r.inflate(6);
  const k = 3.0;
  final img = await renderImage((r.width * k).ceil(), (r.height * k).ceil(), (c) {
    c.scale(k);
    c.translate(-r.left, -r.top);
    _FirmaPainter(strokes, ink: const Color(0xFF000000)).paint(c, r.size);
  });
  await firmaFile(root).writeAsBytes(await encodePng(img), flush: true);
  img.dispose();
  return true;
}

class _FirmaPainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final Color ink;
  _FirmaPainter(this.strokes, {this.ink = const Color(0xFF1D2A4A)});

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in strokes) {
      if (s.length == 1) {
        canvas.drawCircle(s.first, 1.6, Paint()..color = ink);
        continue;
      }
      // pennino: più sottile dove la mano corre
      for (var i = 1; i < s.length; i++) {
        final d = (s[i] - s[i - 1]).distance;
        final w = (3.4 - d * 0.12).clamp(1.2, 3.4);
        canvas.drawLine(
            s[i - 1],
            s[i],
            Paint()
              ..color = ink
              ..strokeWidth = w
              ..strokeCap = StrokeCap.round);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FirmaPainter old) => true;
}
