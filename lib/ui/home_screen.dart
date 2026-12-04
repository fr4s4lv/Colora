import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../app_services.dart';
import '../engine/coloring_pages.dart';
import '../engine/document.dart';
import '../engine/paper.dart';
import '../engine/store.dart';
import 'dialogs.dart';
import 'editor_controller.dart';
import 'editor_screen.dart';
import 'import_flow.dart';

class HomeScreen extends StatefulWidget {
  final AppServices app;
  const HomeScreen({super.key, required this.app});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  AppServices get app => widget.app;

  Future<void> _openDoc(CanvasDocument doc, {EditorTool? tool}) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => EditorScreen(app: app, doc: doc, initialTool: tool),
    ));
    if (doc.dirty) await app.store.save(doc);
    doc.disposeAll();
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    if (mounted) setState(() {});
  }

  Future<void> _new({EditorTool? tool}) async {
    final spec = await showNewDrawingDialog(
      context,
      app,
      initialPaper: tool == EditorTool.spiro ? PaperType.white : PaperType.drawing,
      initialFormat: tool == EditorTool.spiro ? 2 : 0,
    );
    if (spec == null || !mounted) return;
    final doc = await withBusy(
      context,
      CanvasDocument.create(
        name: tool == EditorTool.spiro ? 'Spirografia' : spec.name,
        width: spec.width,
        height: spec.height,
        paper: spec.paper,
        textures: app.textures,
      ),
    );
    if (!mounted) return;
    await _openDoc(doc, tool: tool);
  }

  Future<void> _import(Future<CanvasDocument?> Function() f) async {
    try {
      final doc = await f();
      if (doc != null && mounted) await _openDoc(doc);
    } catch (e) {
      if (mounted) showMessage(context, 'Importazione non riuscita: $e');
    }
  }

  Future<void> _coloringPages() async {
    final page = await showDialog<ColoringPage>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Disegni da colorare'),
        content: SizedBox(
          width: 640,
          height: 520,
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 180,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.85,
            ),
            itemCount: kColoringPages.length,
            itemBuilder: (ctx, i) {
              final p = kColoringPages[i];
              return InkWell(
                onTap: () => Navigator.pop(ctx, p),
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.black12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.all(6),
                        child: AspectRatio(
                          aspectRatio: p.width / p.height,
                          child: CustomPaint(painter: _PagePreview(p)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(p.name, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              );
            },
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Chiudi'))],
      ),
    );
    if (page == null || !mounted) return;
    final doc = await withBusy(context, createFromColoringPage(app, page));
    if (mounted) await _openDoc(doc);
  }

  Future<void> _openMeta(ArtworkMeta m) async {
    try {
      final doc = await withBusy(context, app.store.open(m, app.textures), message: 'Apro il disegno…');
      if (mounted) await _openDoc(doc);
    } catch (e) {
      if (mounted) showMessage(context, 'Impossibile aprire il disegno: $e');
    }
  }

  Future<void> _metaAction(ArtworkMeta m, String action, Rect? origin) async {
    switch (action) {
      case 'open':
        await _openMeta(m);
        break;
      case 'rename':
        final n = await askText(context, title: 'Rinomina', initial: m.name);
        if (n != null && n.isNotEmpty) await app.store.rename(m, n);
        break;
      case 'duplicate':
        await app.store.duplicate(m);
        break;
      case 'export':
        final bytes = await withBusy(context, app.store.exportBytes(m, app.textures));
        if (bytes == null) return;
        final name = '${m.name.replaceAll(RegExp(r'[^A-Za-z0-9À-ÿ _\-]'), '').trim()}.png';
        if (Platform.isIOS || Platform.isAndroid) {
          final dir = await getTemporaryDirectory();
          final f = File('${dir.path}/$name');
          await f.writeAsBytes(bytes, flush: true);
          await Share.shareXFiles([XFile(f.path, mimeType: 'image/png')], sharePositionOrigin: origin);
        } else {
          final path = await FilePicker.platform.saveFile(
              dialogTitle: 'Salva immagine', fileName: name, type: FileType.custom, allowedExtensions: ['png']);
          if (path != null) {
            await File(path.toLowerCase().endsWith('.png') ? path : '$path.png').writeAsBytes(bytes, flush: true);
            if (mounted) showMessage(context, 'Immagine salvata.');
          }
        }
        break;
      case 'delete':
        if (await confirm(context, 'Eliminare «${m.name}»?', 'L\'operazione non si può annullare.',
            ok: 'Elimina')) {
          await app.store.delete(m.id);
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final mobile = Platform.isIOS || Platform.isAndroid;
    final actions = <_Action>[
      _Action(Icons.note_add_outlined, 'Nuovo foglio', 'Disegna liberamente su carta, tela e altro', () => _new()),
      _Action(Icons.auto_awesome_mosaic_outlined, 'Disegni da colorare', 'Mandala, animali, paesaggi…',
          _coloringPages),
      if (mobile)
        _Action(Icons.photo_library_outlined, 'Dalle Foto', 'Un\'immagine dalla libreria',
            () => _import(() => importFromFile(context, app, photos: true))),
      _Action(Icons.folder_open_outlined, mobile ? 'Da File' : 'Apri immagine o PDF',
          'PNG, JPEG, PDF… anche scaricati dal web', () => _import(() => importFromFile(context, app))),
      _Action(Icons.public, 'Da internet', 'Incolla l\'indirizzo di un disegno o PDF',
          () => _import(() => importFromUrl(context, app))),
      _Action(Icons.cyclone, 'Spirografo', 'Ruote e anelli dentati del set originale',
          () => _new(tool: EditorTool.spiro)),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Colora', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: 'Impostazioni',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => showSettingsDialog(context, app.settings),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: app.store,
        builder: (context, _) {
          final items = app.store.items;
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 260,
                    mainAxisExtent: 92,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => _ActionCard(action: actions[i]),
                    childCount: actions.length,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Text('Le mie opere', style: Theme.of(context).textTheme.titleLarge),
                ),
              ),
              if (items.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      'Qui compariranno i disegni. Si salvano da soli mentre si lavora.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: cs.onSurfaceVariant),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 220,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.8,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => _ArtCard(
                        meta: items[i],
                        thumb: app.store.thumbFile(items[i].id),
                        onOpen: () => _openMeta(items[i]),
                        onAction: (a, origin) => _metaAction(items[i], a, origin),
                      ),
                      childCount: items.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Action {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  _Action(this.icon, this.title, this.subtitle, this.onTap);
}

class _ActionCard extends StatelessWidget {
  final _Action action;
  const _ActionCard({required this.action});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: cs.secondaryContainer,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: action.onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(action.icon, size: 32, color: cs.onSecondaryContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(action.title,
                        style: TextStyle(fontWeight: FontWeight.w600, color: cs.onSecondaryContainer)),
                    const SizedBox(height: 2),
                    Text(action.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: cs.onSecondaryContainer.withAlpha(190))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArtCard extends StatelessWidget {
  final ArtworkMeta meta;
  final File thumb;
  final VoidCallback onOpen;
  final void Function(String action, Rect? origin) onAction;
  const _ArtCard({required this.meta, required this.thumb, required this.onOpen, required this.onAction});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                color: const Color(0xFFEDEAE6),
                padding: const EdgeInsets.all(6),
                child: thumb.existsSync()
                    ? Image.file(thumb,
                        key: ValueKey('${meta.id}-${meta.modified.millisecondsSinceEpoch}'),
                        fit: BoxFit.contain,
                        gaplessPlayback: true)
                    : const Icon(Icons.image_outlined, size: 48),
              ),
            ),
            Row(
              children: [
                const SizedBox(width: 10),
                Expanded(
                  child: Text(meta.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                Builder(builder: (bctx) {
                  return PopupMenuButton<String>(
                    onSelected: (a) {
                      final box = bctx.findRenderObject() as RenderBox?;
                      final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
                      onAction(a, origin);
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'open', child: Text('Apri')),
                      PopupMenuItem(value: 'rename', child: Text('Rinomina')),
                      PopupMenuItem(value: 'duplicate', child: Text('Duplica')),
                      PopupMenuItem(value: 'export', child: Text('Esporta immagine')),
                      PopupMenuItem(value: 'delete', child: Text('Elimina')),
                    ],
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PagePreview extends CustomPainter {
  final ColoringPage page;
  _PagePreview(this.page);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / page.width;
    canvas.save();
    canvas.scale(s);
    page.draw(canvas, Size(page.width.toDouble(), page.height.toDouble()));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PagePreview old) => old.page != page;
}
