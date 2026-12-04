import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../engine/document.dart';
import '../engine/stroke.dart';
import 'editor_controller.dart';

/// Superficie di disegno: gestisce penna, dita, mouse e trackpad.
class CanvasView extends StatefulWidget {
  final EditorController ctrl;
  const CanvasView({super.key, required this.ctrl});

  @override
  State<CanvasView> createState() => _CanvasViewState();
}

class _CanvasViewState extends State<CanvasView> {
  final Map<int, Offset> _touches = {};
  int? _drawPointer;
  Offset _downPos = Offset.zero;
  DateTime _downTime = DateTime.now();
  double _downMoved = 0;

  int? _panPointer;
  Offset _panLast = Offset.zero;

  bool _pinching = false;
  double _pinchDist0 = 1;
  Offset _pinchFocal0 = Offset.zero;
  double _scale0 = 1;
  Offset _offset0 = Offset.zero;
  DateTime _pinchTime = DateTime.now();
  bool _pinchMoved = false;

  Offset _pzLastPan = Offset.zero;
  double _pzLastScale = 1;

  EditorController get c => widget.ctrl;

  bool _isPen(PointerEvent e) =>
      e.kind == PointerDeviceKind.stylus || e.kind == PointerDeviceKind.invertedStylus;

  void _startDraw(PointerEvent e) {
    _drawPointer = e.pointer;
    _downPos = e.localPosition;
    _downTime = DateTime.now();
    _downMoved = 0;
    if (c.tool == EditorTool.brush || c.tool == EditorTool.spiro) c.interacting.value = true;
    c.beginInput(e.localPosition, c.pressureOf(e), invertedPen: e.kind == PointerDeviceKind.invertedStylus);
  }

  void _beginPinch() {
    final pts = _touches.values.take(2).toList();
    final a = pts[0], b = pts[1];
    _pinching = true;
    _pinchDist0 = math.max(1.0, (a - b).distance);
    _pinchFocal0 = (a + b) / 2;
    _scale0 = c.scale;
    _offset0 = c.offset;
    _pinchTime = DateTime.now();
    _pinchMoved = false;
  }

  void _updatePinch() {
    final pts = _touches.values.take(2).toList();
    final a = pts[0], b = pts[1];
    final dist = math.max(1.0, (a - b).distance);
    final focal = (a + b) / 2;
    if ((focal - _pinchFocal0).distance > 12 || (dist / _pinchDist0 - 1).abs() > 0.06) _pinchMoved = true;
    final ns = (_scale0 * dist / _pinchDist0).clamp(0.02, 24.0);
    final docFocal = (_pinchFocal0 - _offset0) / _scale0;
    c.setView(ns, focal - docFocal * ns);
  }

  void _down(PointerDownEvent e) {
    if (_isPen(e)) {
      c.stylusSeen = true;
      if (_drawPointer != null) return;
      _startDraw(e);
      return;
    }
    if (e.kind == PointerDeviceKind.mouse) {
      if ((e.buttons & (kSecondaryMouseButton | kMiddleMouseButton)) != 0) {
        _panPointer = e.pointer;
        _panLast = e.localPosition;
        return;
      }
      _startDraw(e);
      return;
    }
    // Dita (o trackpad usato come tocco)
    _touches[e.pointer] = e.localPosition;
    if (_touches.length == 2) {
      if (_drawPointer != null && !_isPenPointerActive) {
        c.cancelInput();
        c.interacting.value = false;
        _drawPointer = null;
      }
      _panPointer = null;
      _beginPinch();
    } else if (_touches.length == 1) {
      if (c.penOnly || _drawPointer != null) {
        _panPointer = e.pointer;
        _panLast = e.localPosition;
      } else {
        _startDraw(e);
      }
    }
  }

  bool _penDrawing = false;
  bool get _isPenPointerActive => _penDrawing;

  void _move(PointerMoveEvent e) {
    if (e.pointer == _drawPointer) {
      _downMoved = math.max(_downMoved, (e.localPosition - _downPos).distance);
      if (_isPen(e)) _penDrawing = true;
      c.moveInput(e.localPosition, c.pressureOf(e));
      return;
    }
    if (_touches.containsKey(e.pointer)) {
      _touches[e.pointer] = e.localPosition;
      if (_pinching && _touches.length >= 2) {
        _updatePinch();
        return;
      }
    }
    if (e.pointer == _panPointer) {
      c.panBy(e.localPosition - _panLast);
      _panLast = e.localPosition;
    }
  }

  void _up(PointerUpEvent e) {
    if (e.pointer == _drawPointer) {
      final tap = _downMoved < 8 && DateTime.now().difference(_downTime).inMilliseconds < 350;
      c.endInput(e.localPosition, tap: tap);
      c.interacting.value = false;
      _drawPointer = null;
      _penDrawing = false;
    }
    final wasPinch = _pinching && _touches.containsKey(e.pointer);
    _touches.remove(e.pointer);
    if (wasPinch && _touches.length < 2) {
      _pinching = false;
      if (!_pinchMoved &&
          DateTime.now().difference(_pinchTime).inMilliseconds < 300 &&
          c.app.settings.twoFingerUndo) {
        c.undo();
      }
      _panPointer = null;
    }
    if (e.pointer == _panPointer) _panPointer = null;
  }

  void _cancel(PointerCancelEvent e) {
    if (e.pointer == _drawPointer) {
      c.cancelInput();
      c.interacting.value = false;
      _drawPointer = null;
      _penDrawing = false;
    }
    _touches.remove(e.pointer);
    if (_touches.length < 2) _pinching = false;
    if (e.pointer == _panPointer) _panPointer = null;
  }

  void _signal(PointerSignalEvent e) {
    if (e is PointerScrollEvent) {
      if (HardwareKeyboard.instance.isShiftPressed) {
        c.panBy(-e.scrollDelta);
      } else {
        c.zoomAt(e.localPosition, math.exp(-e.scrollDelta.dy / 400));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, cons) {
      c.layout(Size(cons.maxWidth, cons.maxHeight));
      return MouseRegion(
        cursor: SystemMouseCursors.precise,
        onExit: (_) => c.setHover(null),
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _down,
          onPointerMove: _move,
          onPointerUp: _up,
          onPointerCancel: _cancel,
          onPointerHover: (e) => c.setHover(e.localPosition),
          onPointerSignal: _signal,
          onPointerPanZoomStart: (e) {
            _pzLastPan = Offset.zero;
            _pzLastScale = 1;
          },
          onPointerPanZoomUpdate: (e) {
            c.panBy(e.pan - _pzLastPan);
            _pzLastPan = e.pan;
            final f = e.scale / _pzLastScale;
            _pzLastScale = e.scale;
            if ((f - 1).abs() > 1e-4) c.zoomAt(e.localPosition, f);
          },
          child: CustomPaint(
            painter: CanvasPainter(c),
            size: Size.infinite,
          ),
        ),
      );
    });
  }
}

class CanvasPainter extends CustomPainter {
  final EditorController c;
  CanvasPainter(this.c) : super(repaint: c.repaint);

  @override
  void paint(Canvas canvas, Size size) {
    final doc = c.doc;
    final tex = c.app.textures;
    canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = const RadialGradient(
            radius: 1.0,
            colors: [Color(0xFF34333A), Color(0xFF1C1B20)],
          ).createShader(Offset.zero & size));
    canvas.save();
    canvas.translate(c.offset.dx, c.offset.dy);
    canvas.scale(c.scale);
    final r = doc.rect;
    canvas.drawRect(
      r.shift(Offset(0, 3 / c.scale)),
      Paint()
        ..color = const Color(0x99000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 14 / c.scale),
    );
    canvas.clipRect(r);
    final fq = c.scale < 1 ? FilterQuality.medium : FilterQuality.low;
    final ip = Paint()..filterQuality = fq;
    final paper = doc.paperImage;
    if (paper != null) canvas.drawImage(paper, Offset.zero, ip);
    final lines = doc.linesVisible ? doc.lines : null;
    if (lines != null && doc.linePlacement == LinePlacement.below) {
      canvas.drawImage(lines, Offset.zero, ip);
    }
    canvas.saveLayer(r, Paint());
    canvas.drawImage(doc.paint, Offset.zero, ip);
    for (final op in List<PaintOp>.of(doc.pending)) {
      op.paint(canvas, tex);
    }
    final cur = c.current;
    if (cur != null) drawStroke(canvas, cur, tex);
    canvas.restore();
    if (lines != null && doc.linePlacement == LinePlacement.above) {
      canvas.drawImage(
          lines,
          Offset.zero,
          Paint()
            ..filterQuality = fq
            ..blendMode = BlendMode.multiply);
    }
    canvas.restore();

    if (c.tool == EditorTool.spiro && c.spiroGuideVisible) _paintSpiro(canvas);
    _paintCursor(canvas);
  }

  void _paintSpiro(Canvas canvas) {
    final rig = c.spiro;
    final tr = rig.track;
    final px = 1 / c.scale;
    canvas.save();
    canvas.translate(c.offset.dx, c.offset.dy);
    canvas.scale(c.scale);

    final outline = Path();
    for (var i = 0; i < tr.n; i += 2) {
      final p = rig.map(tr.xs[i], tr.ys[i]);
      if (i == 0) {
        outline.moveTo(p.dx, p.dy);
      } else {
        outline.lineTo(p.dx, p.dy);
      }
    }
    outline.close();
    const pieceColor = Color(0xFF3949AB);
    if (rig.fixed.inside) {
      // Anello: corona attorno al bordo interno.
      final R = rig.fixed.teeth / (2 * math.pi);
      canvas.drawCircle(
          rig.center,
          (R + 1.6) * rig.pitch,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.2 * rig.pitch
            ..color = pieceColor.withAlpha(40));
    } else {
      canvas.drawPath(outline, Paint()..color = pieceColor.withAlpha(40));
    }
    canvas.drawPath(
        outline,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5 * px
          ..color = pieceColor.withAlpha(170));
    // Denti del pezzo fisso
    final teeth = Paint()
      ..strokeWidth = 1.2 * px
      ..color = pieceColor.withAlpha(150);
    for (var k = 0; k < rig.fixed.teeth; k++) {
      final t = tr.at(k.toDouble());
      final nx = math.sin(t.theta) * rig.side, ny = -math.cos(t.theta) * rig.side;
      canvas.drawLine(rig.map(t.x - nx * 0.35, t.y - ny * 0.35), rig.map(t.x + nx * 0.35, t.y + ny * 0.35), teeth);
    }
    // Maniglia centrale
    canvas.drawCircle(
        rig.center,
        9 * px,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 * px
          ..color = pieceColor);
    canvas.drawLine(rig.center - Offset(14 * px, 0), rig.center + Offset(14 * px, 0), teeth);
    canvas.drawLine(rig.center - Offset(0, 14 * px), rig.center + Offset(0, 14 * px), teeth);

    // Ruota
    const wheelColor = Color(0xFFE65100);
    final w = rig.wheelAt(rig.s);
    final rr = rig.r * rig.pitch;
    canvas.drawCircle(w.center, rr, Paint()..color = wheelColor.withAlpha(45));
    canvas.drawCircle(
        w.center,
        rr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5 * px
          ..color = wheelColor.withAlpha(190));
    final wt = Paint()
      ..strokeWidth = 1.2 * px
      ..color = wheelColor.withAlpha(150);
    for (var k = 0; k < rig.wheelTeeth; k++) {
      final a = w.angle + k * 2 * math.pi / rig.wheelTeeth;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(w.center + dir * (rr - 0.35 * rig.pitch), w.center + dir * (rr + 0.35 * rig.pitch), wt);
    }
    final holes = rig.holes;
    final holeR = math.max(2.5 * px, 0.22 * rig.pitch);
    for (var i = 0; i < holes.length; i++) {
      final p = w.center + Offset(math.cos(w.angle), math.sin(w.angle)) * (holes[i] * rig.pitch);
      final sel = i == rig.hole.clamp(0, holes.length - 1);
      canvas.drawCircle(
          p,
          sel ? holeR * 1.4 : holeR,
          Paint()
            ..style = sel ? PaintingStyle.fill : PaintingStyle.stroke
            ..strokeWidth = 1 * px
            ..color = sel ? const Color(0xFFD50000) : wheelColor.withAlpha(170));
    }
    canvas.restore();
  }

  void _paintCursor(Canvas canvas) {
    final h = c.hover;
    if (h == null || c.tool != EditorTool.brush) return;
    final r = math.max(2.0, c.size * c.scale / 2);
    canvas.drawCircle(
        h,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = const Color(0x99FFFFFF));
    canvas.drawCircle(
        h,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0xAA000000));
  }

  @override
  bool shouldRepaint(covariant CanvasPainter oldDelegate) => oldDelegate.c != c;
}
