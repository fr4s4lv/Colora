import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../app_services.dart';
import '../engine/brushes.dart';
import '../engine/document.dart';
import '../engine/paper.dart';
import 'canvas_view.dart';
import 'color_picker.dart';
import 'dialogs.dart';
import 'editor_controller.dart';
import 'tool_panels.dart';

class EditorScreen extends StatefulWidget {
  final AppServices app;
  final CanvasDocument doc;
  final EditorTool? initialTool;
  const EditorScreen({super.key, required this.app, required this.doc, this.initialTool});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late final EditorController ctrl;
  BrushCategory? openCategory;
  bool showFillOptions = false;
  bool showSpiroPanel = true;

  @override
  void initState() {
    super.initState();
    ctrl = EditorController(widget.app, widget.doc, initialTool: widget.initialTool);
  }

  @override
  void dispose() {
    ctrl.stopSpiroAnim();
    final doc = widget.doc;
    final store = widget.app.store;
    if (doc.dirty || doc.pending.isNotEmpty) store.save(doc);
    ctrl.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    ctrl.stopSpiroAnim();
    await withBusy(context, ctrl.save(), message: 'Salvataggio…');
    if (mounted) Navigator.of(context).pop();
  }

  void _onCategory(BrushCategory cat) {
    setState(() {
      showFillOptions = false;
      if (ctrl.tool == EditorTool.brush && ctrl.brush.category == cat) {
        openCategory = openCategory == cat ? null : cat;
      } else {
        ctrl.selectBrush(ctrl.lastOfCategory[cat] ?? brushesOf(cat).first);
        openCategory = cat;
      }
    });
  }

  void _onFill() {
    setState(() {
      openCategory = null;
      if (ctrl.tool == EditorTool.fill) {
        showFillOptions = !showFillOptions;
      } else {
        ctrl.selectTool(EditorTool.fill);
        showFillOptions = true;
      }
    });
  }

  void _onSpiro() {
    setState(() {
      openCategory = null;
      showFillOptions = false;
      if (ctrl.tool == EditorTool.spiro) {
        showSpiroPanel = !showSpiroPanel;
      } else {
        ctrl.selectTool(EditorTool.spiro);
        showSpiroPanel = true;
      }
    });
  }

  Future<void> _export({required bool share, Rect? origin}) async {
    final doc = ctrl.doc;
    final bytes = await withBusy(context, doc.exportPng(), message: 'Preparo l\'immagine…');
    final safe = doc.name.replaceAll(RegExp(r'[^A-Za-z0-9À-ÿ _\-]'), '').trim();
    final fileName = '${safe.isEmpty ? 'Disegno' : safe}.png';
    if (share || Platform.isIOS || Platform.isAndroid) {
      final dir = await getTemporaryDirectory();
      final f = File('${dir.path}/$fileName');
      await f.writeAsBytes(bytes, flush: true);
      await Share.shareXFiles([XFile(f.path, mimeType: 'image/png')], sharePositionOrigin: origin);
      return;
    }
    final path = await FilePicker.platform.saveFile(
      dialogTitle: 'Salva immagine',
      fileName: fileName,
      type: FileType.custom,
      allowedExtensions: ['png'],
    );
    if (path == null) return;
    final finalPath = path.toLowerCase().endsWith('.png') ? path : '$path.png';
    await File(finalPath).writeAsBytes(bytes, flush: true);
    if (mounted) showMessage(context, 'Immagine salvata.');
  }

  Rect? _originOf(BuildContext c) {
    final box = c.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> _menu(String v, BuildContext buttonContext) async {
    final doc = ctrl.doc;
    switch (v) {
      case 'fit':
        ctrl.fit();
        break;
      case 'save':
        await _export(share: false, origin: _originOf(buttonContext));
        break;
      case 'share':
        await _export(share: true, origin: _originOf(buttonContext));
        break;
      case 'paper':
        final p = await pickPaper(context, widget.app.textures, doc.paper);
        if (p != null) {
          await doc.setPaper(p, widget.app.textures);
          ctrl.repaint.ping();
          ctrl.save();
        }
        break;
      case 'lines':
        doc.linePlacement = doc.linePlacement == LinePlacement.above ? LinePlacement.below : LinePlacement.above;
        doc.dirty = true;
        ctrl.repaint.ping();
        setState(() {});
        break;
      case 'hideLines':
        doc.linesVisible = !doc.linesVisible;
        doc.dirty = true;
        ctrl.repaint.ping();
        setState(() {});
        break;
      case 'rename':
        final n = await askText(context, title: 'Rinomina', initial: doc.name);
        if (n != null && n.isNotEmpty) {
          doc.name = n;
          doc.dirty = true;
          setState(() {});
          ctrl.save();
        }
        break;
      case 'clear':
        if (await confirm(context, 'Cancellare tutto il colore?',
            'Le linee del disegno e la carta restano. Si può annullare con ↶.',
            ok: 'Cancella')) {
          ctrl.clearAll();
        }
        break;
      case 'settings':
        await showSettingsDialog(context, widget.app.settings);
        ctrl.settingsChanged();
        break;
    }
  }

  Widget _topBar(bool wide) {
    final doc = ctrl.doc;
    final desktop = Platform.isMacOS || Platform.isWindows || Platform.isLinux;
    return Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 1,
      child: SizedBox(
        height: 56,
        child: Row(
          children: [
            IconButton(tooltip: 'Torna alla galleria', icon: const Icon(Icons.arrow_back), onPressed: _close),
            if (wide)
              Expanded(
                child: Text(doc.name,
                    style: Theme.of(context).textTheme.titleMedium, overflow: TextOverflow.ellipsis),
              )
            else
              const Spacer(),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.gesture),
                    label: wide ? const Text('Libera') : null,
                    tooltip: 'Modalità libera'),
                ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.format_shapes),
                    label: wide ? const Text('Guidata') : null,
                    tooltip: 'Modalità guidata: non esce dai bordi'),
              ],
              selected: {ctrl.guided},
              onSelectionChanged: (s) => ctrl.setGuided(s.first),
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: 'Annulla',
              icon: const Icon(Icons.undo),
              onPressed: doc.canUndo ? ctrl.undo : null,
            ),
            IconButton(
              tooltip: 'Ripeti',
              icon: const Icon(Icons.redo),
              onPressed: doc.canRedo ? ctrl.redo : null,
            ),
            if (wide)
              IconButton(tooltip: 'Adatta alla finestra', icon: const Icon(Icons.fit_screen), onPressed: ctrl.fit),
            Builder(builder: (bctx) {
              return PopupMenuButton<String>(
                tooltip: 'Altro',
                onSelected: (v) => _menu(v, bctx),
                itemBuilder: (_) => [
                  if (!wide) const PopupMenuItem(value: 'fit', child: Text('Adatta alla finestra')),
                  if (desktop) const PopupMenuItem(value: 'save', child: Text('Salva come PNG…')),
                  PopupMenuItem(
                      value: 'share', child: Text(desktop ? 'Condividi…' : 'Condividi / Salva in Foto…')),
                  const PopupMenuDivider(),
                  PopupMenuItem(value: 'paper', child: Text('Carta: ${doc.paper.label}…')),
                  if (doc.lines != null) ...[
                    PopupMenuItem(
                      value: 'lines',
                      child: Text(doc.linePlacement == LinePlacement.above
                          ? 'Metti l\'immagine sotto il colore'
                          : 'Metti le linee sopra il colore'),
                    ),
                    PopupMenuItem(
                      value: 'hideLines',
                      child: Text(doc.linesVisible ? 'Nascondi il disegno' : 'Mostra il disegno'),
                    ),
                  ],
                  const PopupMenuItem(value: 'rename', child: Text('Rinomina…')),
                  const PopupMenuItem(value: 'clear', child: Text('Cancella tutto il colore')),
                  const PopupMenuDivider(),
                  const PopupMenuItem(value: 'settings', child: Text('Impostazioni…')),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _overlays(bool wide) {
    final cat = openCategory;
    return Stack(
      children: [
        if (cat != null || (showFillOptions && ctrl.tool == EditorTool.fill))
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() {
                openCategory = null;
                showFillOptions = false;
              }),
            ),
          ),
        if (cat != null)
          Positioned(
            left: 8,
            top: wide ? 8 : null,
            bottom: wide ? null : 8,
            right: wide ? null : 8,
            child: BrushPickerPanel(
              ctrl: ctrl,
              category: cat,
              onClose: () => setState(() => openCategory = null),
            ),
          ),
        if (showFillOptions && ctrl.tool == EditorTool.fill)
          Positioned(
            left: 8,
            top: wide ? 8 : null,
            bottom: wide ? null : 8,
            child: FillOptionsPanel(ctrl: ctrl, onClose: () => setState(() => showFillOptions = false)),
          ),
        if (ctrl.tool == EditorTool.spiro && showSpiroPanel)
          Positioned(
            right: 8,
            left: wide ? null : 8,
            bottom: 8,
            child: SpiroPanel(ctrl: ctrl, compact: !wide),
          ),
        if (ctrl.busy)
          const Positioned(
            top: 12,
            right: 12,
            child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 3)),
          ),
        if (ctrl.guided)
          Positioned(
            top: 8,
            right: ctrl.busy ? 44 : 8,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(140),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('Guidata', style: TextStyle(color: Colors.white, fontSize: 12)),
              ),
            ),
          ),
      ],
    );
  }

  Widget _phoneBottom() {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => _phoneColors(),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: ctrl.color,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.black26, width: 2),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(child: SizeOpacityControls(ctrl: ctrl, compact: true)),
          ],
        ),
      ),
    );
  }

  void _phoneColors() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SizedBox(
        height: MediaQuery.of(ctx).size.height * 0.6,
        child: ListenableBuilder(
          listenable: ctrl,
          builder: (ctx, _) => Column(
            children: [
              ListTile(
                leading: CircleAvatar(backgroundColor: ctrl.color),
                title: const Text('Colore'),
                trailing: TextButton.icon(
                  icon: const Icon(Icons.palette_outlined),
                  label: const Text('Altri colori'),
                  onPressed: () async {
                    final c = await showHsvPicker(ctx, ctrl.color);
                    if (c != null) ctrl.setColor(c);
                  },
                ),
              ),
              Expanded(
                child: PaletteView(
                  current: ctrl.color,
                  recent: ctrl.recent,
                  swatch: 34,
                  onPick: (c) {
                    ctrl.setColor(c);
                    Navigator.pop(ctx);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ctrl,
      builder: (context, _) {
        return LayoutBuilder(builder: (context, cons) {
          final wide = cons.maxWidth >= 760;
          final canvas = Stack(
            children: [
              Positioned.fill(child: CanvasView(ctrl: ctrl)),
              Positioned.fill(child: _overlays(wide)),
            ],
          );
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) _close();
            },
            child: Scaffold(
            backgroundColor: const Color(0xFFDAD5CE),
            body: SafeArea(
              bottom: !wide,
              child: Column(
                children: [
                  _topBar(wide),
                  Expanded(
                    child: wide
                        ? Row(
                            children: [
                              ToolRail(
                                ctrl: ctrl,
                                vertical: true,
                                onCategory: _onCategory,
                                onFill: _onFill,
                                onSpiro: _onSpiro,
                              ),
                              Expanded(child: canvas),
                              SizedBox(width: 270, child: SidePanel(ctrl: ctrl)),
                            ],
                          )
                        : canvas,
                  ),
                  if (!wide) ...[
                    _phoneBottom(),
                    ToolRail(
                      ctrl: ctrl,
                      vertical: false,
                      onCategory: _onCategory,
                      onFill: _onFill,
                      onSpiro: _onSpiro,
                    ),
                  ],
                ],
              ),
            ),
          ),
          );
        });
      },
    );
  }
}
