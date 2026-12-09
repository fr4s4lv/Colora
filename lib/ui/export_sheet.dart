import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:image/image.dart' as im;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../engine/document.dart';
import '../engine/util.dart';
import 'dialogs.dart';
import 'theme.dart';

enum ExportFormat { png, transparent, jpg, pdf, pdfA3 }

extension ExportFormatInfo on ExportFormat {
  String get label => switch (this) {
        ExportFormat.png => 'PNG',
        ExportFormat.transparent => 'PNG trasparente',
        ExportFormat.jpg => 'JPEG',
        ExportFormat.pdf => 'PDF (A4)',
        ExportFormat.pdfA3 => 'PDF (A3)',
      };
  String get ext => switch (this) {
        ExportFormat.jpg => 'jpg',
        ExportFormat.pdf || ExportFormat.pdfA3 => 'pdf',
        _ => 'png',
      };
  String get mime => switch (this) {
        ExportFormat.jpg => 'image/jpeg',
        ExportFormat.pdf || ExportFormat.pdfA3 => 'application/pdf',
        _ => 'image/png',
      };
  String get hint => switch (this) {
        ExportFormat.png => 'Qualità piena, con la carta.',
        ExportFormat.transparent => 'Senza carta: solo linee e colori, per montaggi e adesivi.',
        ExportFormat.jpg => 'File più leggero, adatto a messaggi e social.',
        ExportFormat.pdf => 'Pagina A4 pronta da stampare.',
        ExportFormat.pdfA3 => 'Pagina A3 pronta da stampare (o da ridurre in A4).',
      };
}

bool get _photosSupported => Platform.isIOS || Platform.isMacOS || Platform.isAndroid;

String get photosLabel => Platform.isWindows ? 'Salva in Immagini' : 'Salva in Foto';

Uint8List _jpg(List<Object> a) {
  final rgba = a[0] as Uint8List;
  final w = a[1] as int, h = a[2] as int;
  final image = im.Image.fromBytes(width: w, height: h, bytes: rgba.buffer, numChannels: 4);
  return Uint8List.fromList(im.encodeJpg(image, quality: 92));
}

Future<Uint8List> encodeArtwork(CanvasDocument doc, ExportFormat f) async {
  switch (f) {
    case ExportFormat.png:
      return doc.exportPng();
    case ExportFormat.transparent:
      return doc.exportPng(withPaper: false);
    case ExportFormat.jpg:
      final img = await doc.compositeImage();
      final px = await rawRgba(img);
      final w = img.width, h = img.height;
      img.dispose();
      return compute(_jpg, <Object>[px, w, h]);
    case ExportFormat.pdf:
    case ExportFormat.pdfA3:
      final png = await doc.exportPng();
      final pdf = pw.Document(title: doc.name, creator: 'Pictura');
      final image = pw.MemoryImage(png);
      final page = f == ExportFormat.pdfA3 ? PdfPageFormat.a3 : PdfPageFormat.a4;
      final format = doc.width > doc.height ? page.landscape : page;
      pdf.addPage(pw.Page(
        pageFormat: format,
        margin: const pw.EdgeInsets.all(28),
        build: (_) => pw.Center(child: pw.Image(image, fit: pw.BoxFit.contain)),
      ));
      return pdf.save();
  }
}

String _fileName(CanvasDocument doc, ExportFormat f) {
  final safe = doc.name.replaceAll(RegExp(r'[^A-Za-z0-9À-ÿ _\-]'), '').trim();
  return '${safe.isEmpty ? 'Disegno' : safe}.${f.ext}';
}

/// Salva nella libreria Foto (iPhone, iPad, Mac) o nella cartella Immagini (Windows).
Future<String> saveToGallery(Uint8List bytes, String fileName) async {
  if (Platform.isWindows) {
    final home = Platform.environment['USERPROFILE'] ?? '';
    final dir = Directory('$home\\Pictures\\Pictura');
    if (!await dir.exists()) await dir.create(recursive: true);
    var name = fileName;
    final dot = name.lastIndexOf('.');
    for (var i = 2; await File('${dir.path}\\$name').exists(); i++) {
      name = '${fileName.substring(0, dot)} ($i)${fileName.substring(dot)}';
    }
    await File('${dir.path}\\$name').writeAsBytes(bytes, flush: true);
    return 'Salvato in Immagini › Pictura';
  }
  if (!_photosSupported) throw UnsupportedError('Galleria non disponibile');
  if (!await Gal.hasAccess(toAlbum: true)) {
    final ok = await Gal.requestAccess(toAlbum: true);
    if (!ok) return 'Accesso a Foto non consentito: si può abilitare nelle Impostazioni del sistema.';
  }
  final tmp = await getTemporaryDirectory();
  final f = File('${tmp.path}/$fileName');
  await f.writeAsBytes(bytes, flush: true);
  await Gal.putImage(f.path, album: 'Pictura');
  return 'Salvato in Foto, album «Pictura»';
}

/// Salva su un file scelto dall'utente. Restituisce false se annullato.
Future<bool> saveToFile(Uint8List bytes, String fileName, ExportFormat f) async {
  final mobile = Platform.isIOS || Platform.isAndroid;
  final path = await FilePicker.platform.saveFile(
    dialogTitle: 'Salva il disegno',
    fileName: fileName,
    type: FileType.custom,
    allowedExtensions: [f.ext],
    bytes: mobile ? bytes : null,
  );
  if (path == null) return false;
  if (!mobile) {
    final finalPath = path.toLowerCase().endsWith('.${f.ext}') ? path : '$path.${f.ext}';
    await File(finalPath).writeAsBytes(bytes, flush: true);
  }
  return true;
}

Future<void> shareArtwork(Uint8List bytes, String fileName, ExportFormat f, Rect? origin) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$fileName');
  await file.writeAsBytes(bytes, flush: true);
  await Share.shareXFiles([XFile(file.path, mimeType: f.mime)], sharePositionOrigin: origin);
}

/// Finestra «Salva»: formato e destinazione.
Future<void> showSaveSheet(BuildContext context, CanvasDocument doc, {Rect? origin}) async {
  var format = ExportFormat.png;
  final action = await showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) => AlertDialog(
        backgroundColor: Studio.panelSolid,
        title: const Text('Salva il disegno'),
        content: SizedBox(
          width: 380,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('FORMATO', style: Studio.label),
            const SizedBox(height: 6),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final f in ExportFormat.values)
                ChoiceChip(label: Text(f.label), selected: format == f, onSelected: (_) => setS(() => format = f)),
            ]),
            const SizedBox(height: 8),
            Text(format.hint, style: const TextStyle(color: Studio.textDim, fontSize: 13)),
            const SizedBox(height: 18),
            if (format != ExportFormat.pdf && format != ExportFormat.pdfA3 && (_photosSupported || Platform.isWindows))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.pop(ctx, 'photos'),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(photosLabel),
                  ),
                ),
              ),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(ctx, 'file'),
                icon: const Icon(Icons.save_alt_rounded),
                label: const Text('Salva su file…'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(ctx, 'share'),
                icon: const Icon(Icons.ios_share_rounded),
                label: const Text('Condividi…'),
              ),
            ),
          ]),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annulla'))],
      ),
    ),
  );
  if (action == null || !context.mounted) return;
  final bytes = await withBusy(context, encodeArtwork(doc, format), message: 'Preparazione del file…');
  final name = _fileName(doc, format);
  try {
    switch (action) {
      case 'photos':
        final msg = await saveToGallery(bytes, name);
        if (context.mounted) showMessage(context, msg);
        break;
      case 'file':
        if (await saveToFile(bytes, name, format) && context.mounted) showMessage(context, 'File salvato');
        break;
      case 'share':
        await shareArtwork(bytes, name, format, origin);
        break;
    }
  } catch (e) {
    if (context.mounted) showMessage(context, 'Salvataggio non riuscito: $e');
  }
}
