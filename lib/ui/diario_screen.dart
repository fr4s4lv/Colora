import 'dart:io';

import 'package:flutter/material.dart';

import '../app_services.dart';
import '../engine/challenges.dart';
import '../engine/store.dart';
import 'theme.dart';

const _mesi = ['Gennaio', 'Febbraio', 'Marzo', 'Aprile', 'Maggio', 'Giugno', 'Luglio', 'Agosto', 'Settembre', 'Ottobre', 'Novembre', 'Dicembre'];
const _giorniSett = ['L', 'M', 'M', 'G', 'V', 'S', 'D'];

/// Sfida del giorno e diario: un calendario delle opere.
class DiarioScreen extends StatefulWidget {
  final AppServices app;
  final Future<void> Function(Sfida s) onSfida;
  final Future<void> Function(ArtworkMeta m) onOpen;
  const DiarioScreen({super.key, required this.app, required this.onSfida, required this.onOpen});

  @override
  State<DiarioScreen> createState() => _DiarioScreenState();
}

class _DiarioScreenState extends State<DiarioScreen> {
  late DateTime mese;
  String? giornoScelto;

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    mese = DateTime(n.year, n.month);
    giornoScelto = dayKey(n);
  }

  Map<String, List<ArtworkMeta>> get _perGiorno {
    final m = <String, List<ArtworkMeta>>{};
    for (final a in widget.app.store.items) {
      (m[dayKey(a.created)] ??= []).add(a);
    }
    return m;
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.app.store;
    return Scaffold(
      backgroundColor: Studio.fondoPagina.last,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Studio.text,
        title: Text('Sfide e diario', style: Studio.titolo(22)),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final oggi = DateTime.now();
            final sfida = sfidaDel(oggi);
            final fila = giorniDiFila(store.giorni, oggi);
            final perGiorno = _perGiorno;
            final scelte = perGiorno[giornoScelto] ?? const <ArtworkMeta>[];
            final wide = MediaQuery.sizeOf(context).width >= 900;
            final sfidaCard = _SfidaCard(sfida: sfida, onStart: () => widget.onSfida(sfida), fila: fila, giorni: store.giorni.length);
            final cal = _Calendario(
              mese: mese,
              perGiorno: perGiorno,
              attivi: store.giorni,
              scelto: giornoScelto,
              thumb: store.thumbFile,
              onMese: (d) => setState(() => mese = DateTime(mese.year, mese.month + d)),
              onGiorno: (k) => setState(() => giornoScelto = k),
            );
            final lista = _OpereDelGiorno(
              giorno: giornoScelto,
              opere: scelte,
              thumb: store.thumbFile,
              onOpen: widget.onOpen,
            );
            if (wide) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: 360, child: Column(children: [sfidaCard, const SizedBox(height: 16), Expanded(child: lista)])),
                  const SizedBox(width: 24),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: cal),
                      ),
                    ),
                  ),
                ]),
              );
            }
            return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
              sfidaCard,
              const SizedBox(height: 16),
              cal,
              const SizedBox(height: 16),
              SizedBox(height: 260, child: lista),
            ]);
          },
        ),
      ),
    );
  }
}

class _SfidaCard extends StatelessWidget {
  final Sfida sfida;
  final VoidCallback onStart;
  final int fila, giorni;
  const _SfidaCard({required this.sfida, required this.onStart, required this.fila, required this.giorni});

  @override
  Widget build(BuildContext context) {
    final tinte = Studio.tinte(const [Color(0xFF5A3A2A), Color(0xFF3A2418)]);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: tinte, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: Studio.palette.shadow, blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.wb_sunny_rounded, size: 18, color: Studio.accent),
          const SizedBox(width: 8),
          Text('SFIDA DI OGGI', style: Studio.body.copyWith(fontSize: 12, letterSpacing: 1.2, color: Studio.textDim)),
        ]),
        const SizedBox(height: 10),
        Text(sfida.tema, style: Studio.titolo(24)),
        const SizedBox(height: 8),
        Text(sfida.consiglio, style: Studio.body.copyWith(color: Studio.textDim, height: 1.35)),
        const SizedBox(height: 16),
        Row(children: [
          FilledButton.icon(onPressed: onStart, icon: const Icon(Icons.brush_rounded, size: 18), label: const Text('Comincia')),
          const Spacer(),
          Icon(Icons.local_fire_department_rounded, size: 20, color: fila > 0 ? const Color(0xFFE8833A) : Studio.textDim),
          const SizedBox(width: 4),
          Text(
            fila == 0 ? 'Nessun giorno di fila' : (fila == 1 ? '1 giorno di fila' : '$fila giorni di fila'),
            style: Studio.body,
          ),
        ]),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerRight,
          child: Text(giorni == 1 ? '1 giorno di disegno in tutto' : '$giorni giorni di disegno in tutto', style: Studio.body.copyWith(fontSize: 12, color: Studio.textDim)),
        ),
      ]),
    );
  }
}

class _Calendario extends StatelessWidget {
  final DateTime mese;
  final Map<String, List<ArtworkMeta>> perGiorno;
  final Set<String> attivi;
  final String? scelto;
  final File Function(String id) thumb;
  final void Function(int delta) onMese;
  final void Function(String key) onGiorno;
  const _Calendario({
    required this.mese,
    required this.perGiorno,
    required this.attivi,
    required this.scelto,
    required this.thumb,
    required this.onMese,
    required this.onGiorno,
  });

  @override
  Widget build(BuildContext context) {
    final primo = DateTime(mese.year, mese.month, 1);
    final nGiorni = DateTime(mese.year, mese.month + 1, 0).day;
    final vuoti = primo.weekday - 1;
    final oggi = dayKey(DateTime.now());
    final celle = vuoti + nGiorni;
    final righe = (celle / 7).ceil();
    return StudioPanel(
      radius: 22,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
      child: Column(children: [
        Row(children: [
          StudioIconButton(icon: Icons.chevron_left_rounded, tooltip: 'Mese precedente', onPressed: () => onMese(-1)),
          Expanded(
            child: Center(child: Text('${_mesi[mese.month - 1]} ${mese.year}', style: Studio.titolo(20))),
          ),
          StudioIconButton(icon: Icons.chevron_right_rounded, tooltip: 'Mese successivo', onPressed: () => onMese(1)),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          for (final g in _giorniSett)
            Expanded(child: Center(child: Text(g, style: Studio.body.copyWith(color: Studio.textDim, fontSize: 12)))),
        ]),
        const SizedBox(height: 6),
        for (var r = 0; r < righe; r++)
          Row(children: [
            for (var c = 0; c < 7; c++)
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: () {
                    final i = r * 7 + c - vuoti + 1;
                    if (i < 1 || i > nGiorni) return const SizedBox.shrink();
                    final k = dayKey(DateTime(mese.year, mese.month, i));
                    final opere = perGiorno[k] ?? const <ArtworkMeta>[];
                    return _Cella(
                      giorno: i,
                      opere: opere,
                      attivo: attivi.contains(k),
                      oggi: k == oggi,
                      scelto: k == scelto,
                      thumb: thumb,
                      onTap: () => onGiorno(k),
                    );
                  }(),
                ),
              ),
          ]),
      ]),
    );
  }
}

class _Cella extends StatelessWidget {
  final int giorno;
  final List<ArtworkMeta> opere;
  final bool attivo, oggi, scelto;
  final File Function(String id) thumb;
  final VoidCallback onTap;
  const _Cella({
    required this.giorno,
    required this.opere,
    required this.attivo,
    required this.oggi,
    required this.scelto,
    required this.thumb,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final f = opere.isEmpty ? null : thumb(opere.first.id);
    final hasThumb = f != null && f.existsSync();
    return Padding(
      padding: const EdgeInsets.all(3),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: attivo ? Studio.ink(18) : null,
            border: Border.all(
              color: scelto ? Studio.accent : (oggi ? Studio.ink(90) : Colors.transparent),
              width: scelto ? 2.2 : 1.2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(fit: StackFit.expand, children: [
            if (hasThumb)
              Opacity(opacity: 0.9, child: Image.file(f, fit: BoxFit.cover, cacheWidth: 160, gaplessPlayback: true)),
            Align(
              alignment: Alignment.topLeft,
              child: Container(
                margin: const EdgeInsets.all(4),
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: hasThumb
                    ? BoxDecoration(color: Studio.palette.bg.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(6))
                    : null,
                child: Text('$giorno',
                    style: Studio.body.copyWith(fontSize: 12, fontWeight: oggi ? FontWeight.w800 : FontWeight.w500)),
              ),
            ),
            if (opere.length > 1)
              Align(
                alignment: Alignment.bottomRight,
                child: Container(
                  margin: const EdgeInsets.all(4),
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(color: Studio.accent, borderRadius: BorderRadius.circular(8)),
                  child: Text('${opere.length}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                ),
              ),
            if (attivo && !hasThumb)
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(color: Studio.accent, shape: BoxShape.circle),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

class _OpereDelGiorno extends StatelessWidget {
  final String? giorno;
  final List<ArtworkMeta> opere;
  final File Function(String id) thumb;
  final Future<void> Function(ArtworkMeta m) onOpen;
  const _OpereDelGiorno({required this.giorno, required this.opere, required this.thumb, required this.onOpen});

  String _titolo() {
    final g = giorno;
    if (g == null) return '';
    final d = DateTime.tryParse(g);
    if (d == null) return g;
    if (g == dayKey(DateTime.now())) return 'Oggi';
    return '${d.day} ${_mesi[d.month - 1].toLowerCase()} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(_titolo(), style: Studio.titolo(18)),
      const SizedBox(height: 8),
      Expanded(
        child: opere.isEmpty
            ? Text('Nessuna opera iniziata in questo giorno.', style: Studio.body.copyWith(color: Studio.textDim))
            : GridView.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 160,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.85,
                ),
                itemCount: opere.length,
                itemBuilder: (ctx, i) {
                  final m = opere[i];
                  final f = thumb(m.id);
                  return InkWell(
                    onTap: () => onOpen(m),
                    borderRadius: BorderRadius.circular(12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: f.existsSync()
                              ? Image.file(f, fit: BoxFit.cover, cacheWidth: 300)
                              : Container(color: Studio.paper),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(m.challenge.isNotEmpty ? '★ ${m.name}' : m.name,
                          style: Studio.body.copyWith(fontSize: 12.5), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ]),
                  );
                },
              ),
      ),
    ]);
  }
}
