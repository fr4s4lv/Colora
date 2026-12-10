import 'package:flutter/material.dart';

/// Colori di un tema dell'interfaccia.
class StudioPalette {
  final Brightness brightness;
  final Color bg, bgDeep, panel, panelSolid, raised, line, text, textDim, textFaint, accent, accentSoft, onAccent;
  final Color shadow;
  const StudioPalette({
    required this.brightness,
    required this.bg,
    required this.bgDeep,
    required this.panel,
    required this.panelSolid,
    required this.raised,
    required this.line,
    required this.text,
    required this.textDim,
    required this.textFaint,
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.shadow,
  });
}

/// Tema scuro «studio»: il foglio risalta e lo schermo stanca meno.
const kStudioScuro = StudioPalette(
  brightness: Brightness.dark,
  bg: Color(0xFF2A292D),
  bgDeep: Color(0xFF1B1A1E),
  panel: Color(0xFF1F1F23),
  panelSolid: Color(0xFF222226),
  raised: Color(0xFF2E2E33),
  line: Color(0x1FFFFFFF),
  text: Color(0xF2FFFFFF),
  textDim: Color(0x99FFFFFF),
  textFaint: Color(0x61FFFFFF),
  accent: Color(0xFFFF8A3D),
  accentSoft: Color(0x33FF8A3D),
  onAccent: Color(0xFF2A1200),
  shadow: Color(0x66000000),
);

/// Tema chiaro «carta da disegno»: avorio caldo, testi bruni, accento terracotta.
const kStudioChiaro = StudioPalette(
  brightness: Brightness.light,
  bg: Color(0xFFE9E3D8),
  bgDeep: Color(0xFFF5EFE4),
  panel: Color(0xFFFFFDF9),
  panelSolid: Color(0xFFFFFCF6),
  raised: Color(0xFFEFE7DA),
  line: Color(0x1F3A2E22),
  text: Color(0xF23A2E22),
  textDim: Color(0xB35A4A38),
  textFaint: Color(0x806E5E4C),
  accent: Color(0xFFC8572E),
  accentSoft: Color(0x2EC8572E),
  onAccent: Color(0xFFFFFFFF),
  shadow: Color(0x2A5A4020),
);

/// Palette e stili dell'interfaccia "studio" di Pictura. I colori dipendono dal tema scelto
/// (chiaro, scuro o automatico); il foglio resta sempre color carta.
class Studio {
  static StudioPalette _p = kStudioScuro;
  static StudioPalette get palette => _p;
  static bool get isLight => _p.brightness == Brightness.light;

  /// Sceglie il tema: 'chiaro', 'scuro' o 'auto' (segue il sistema).
  static bool apply(String pref, Brightness platform) {
    final light = pref == 'chiaro' || (pref == 'auto' && platform == Brightness.light);
    final next = light ? kStudioChiaro : kStudioScuro;
    final changed = !identical(next, _p);
    _p = next;
    return changed;
  }

  static Color get bg => _p.bg; // fondo attorno al foglio
  static Color get bgDeep => _p.bgDeep;
  static Color get panel => _p.panel; // pannelli flottanti
  static Color get panelSolid => _p.panelSolid;
  static Color get raised => _p.raised;
  static Color get line => _p.line;
  static Color get text => _p.text;
  static Color get textDim => _p.textDim;
  static Color get textFaint => _p.textFaint;
  static Color get accent => _p.accent;
  static Color get accentSoft => _p.accentSoft;
  static Color get onAccent => _p.onAccent;
  static const Color paper = Color(0xFFF7F3EC);

  /// Carattere con le grazie per i titoli: quelli di sistema (Georgia su Mac, iPad e Windows),
  /// con alternative se mancano.
  static const String serif = 'Georgia';
  static const List<String> serifFallback = ['Palatino', 'Baskerville', 'Book Antiqua', 'Times New Roman', 'Noto Serif', 'serif'];

  /// Stile per i titoli, con le grazie.
  static TextStyle titolo(double size, {Color? color, FontWeight weight = FontWeight.w700, FontStyle? style}) => TextStyle(
        fontFamily: serif,
        fontFamilyFallback: serifFallback,
        fontSize: size,
        fontWeight: weight,
        fontStyle: style,
        color: color ?? text,
        letterSpacing: -0.2,
        height: 1.15,
      );

  /// Nel tema chiaro i colori delle schede diventano tinte pastello su carta.
  static List<Color> tinte(List<Color> g) {
    if (!isLight) return g;
    return [
      for (var i = 0; i < g.length; i++)
        () {
          final h = HSLColor.fromColor(g[0]);
          return h
              .withSaturation((h.saturation * 1.6 + 0.18).clamp(0.0, 0.62))
              .withLightness(i == 0 ? 0.9 : 0.84)
              .toColor();
        }(),
    ];
  }

  /// Fondo della pagina (sfumatura radiale calda).
  static List<Color> get fondoPagina =>
      isLight ? const [Color(0xFFFFF8EC), Color(0xFFF1E8DA)] : const [Color(0xFF3A2E2A), Color(0xFF1B1A1E)];

  /// Fondo attorno al foglio nell'editor: neutro, per non falsare i colori.
  static List<Color> get fondoTavolo =>
      isLight ? const [Color(0xFFE4DED4), Color(0xFFCFC8BD)] : const [Color(0xFF34333A), Color(0xFF1C1B20)];

  /// Velo del colore del testo con l'opacità data (bianco nel tema scuro, bruno in quello chiaro).
  static Color ink(int alpha) => isLight ? Color.fromARGB(alpha, 0x3A, 0x2E, 0x22) : Color.fromARGB(alpha, 255, 255, 255);

  static BoxDecoration panelDecoration({double radius = 18}) => BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: line),
        boxShadow: [
          BoxShadow(color: _p.shadow, blurRadius: 24, offset: const Offset(0, 10)),
          BoxShadow(color: _p.shadow.withValues(alpha: _p.shadow.a * 0.5), blurRadius: 4, offset: const Offset(0, 1)),
        ],
      );

  static TextStyle get label => TextStyle(
    color: textDim,
    fontSize: 11.5,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
  );

  static TextStyle get body => TextStyle(color: text, fontSize: 13.5, fontWeight: FontWeight.w500);
  static TextStyle get title => TextStyle(color: text, fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 0.2);

  static ThemeData theme() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: _p.brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        brightness: _p.brightness,
      ).copyWith(
        primary: accent,
        onPrimary: onAccent,
        surface: panelSolid,
        onSurface: text,
      ),
    );
    return base.copyWith(
      scaffoldBackgroundColor: bgDeep,
      dialogTheme: DialogThemeData(
        backgroundColor: panelSolid,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(22))),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: panelSolid,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
        textStyle: body,
      ),
      sliderTheme: base.sliderTheme.copyWith(
        activeTrackColor: accent,
        inactiveTrackColor: Studio.ink(0x33),
        thumbColor: isLight ? accent : Colors.white,
        overlayColor: accentSoft,
        trackHeight: 3,
      ),
      tooltipTheme: const TooltipThemeData(
        waitDuration: Duration(milliseconds: 500),
        decoration: BoxDecoration(color: Color(0xEE000000), borderRadius: BorderRadius.all(Radius.circular(8))),
        textStyle: TextStyle(color: Colors.white, fontSize: 12),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      // Passaggi morbidi tra le schermate: la nuova si apre con un leggero ingrandimento.
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
        TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
        TargetPlatform.windows: ZoomPageTransitionsBuilder(),
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.linux: ZoomPageTransitionsBuilder(),
      }),
    );
  }
}

/// Pulsante tondo con icona, per le barre flottanti.
class StudioIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool active;
  final double size;
  const StudioIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.active = false,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onPressed,
        radius: size / 2 + 4,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? Studio.accentSoft : Colors.transparent,
          ),
          child: Icon(
            icon,
            size: size * 0.52,
            color: !enabled
                ? Studio.textFaint
                : active
                    ? Studio.accent
                    : Studio.text,
          ),
        ),
      ),
    );
  }
}

/// Selettore a due posizioni stile "pillola".
class PillToggle<T> extends StatelessWidget {
  final List<(T, String, IconData)> options;
  final T value;
  final ValueChanged<T> onChanged;
  final bool showLabels;
  const PillToggle({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.showLabels = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: Studio.ink(0x14), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final o in options)
            GestureDetector(
              onTap: () => onChanged(o.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: EdgeInsets.symmetric(horizontal: showLabels ? 12 : 9, vertical: 6),
                decoration: BoxDecoration(
                  color: o.$1 == value ? Studio.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(o.$3, size: 16, color: o.$1 == value ? const Color(0xFF2A1200) : Studio.textDim),
                  if (showLabels) ...[
                    const SizedBox(width: 6),
                    Text(
                      o.$2,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: o.$1 == value ? const Color(0xFF2A1200) : Studio.textDim,
                      ),
                    ),
                  ],
                ]),
              ),
            ),
        ],
      ),
    );
  }
}

/// Pannello flottante con stile coerente.
class StudioPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  const StudioPanel({super.key, required this.child, this.padding = const EdgeInsets.all(10), this.radius = 18});

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Container(
        padding: padding,
        decoration: Studio.panelDecoration(radius: radius),
        child: child,
      ),
    );
  }
}

const List<String> kMesi = ['gen', 'feb', 'mar', 'apr', 'mag', 'giu', 'lug', 'ago', 'set', 'ott', 'nov', 'dic'];

String dataBreve(DateTime d) {
  final now = DateTime.now();
  final hh = d.hour.toString().padLeft(2, '0');
  final mm = d.minute.toString().padLeft(2, '0');
  if (d.year == now.year && d.month == now.month && d.day == now.day) return 'Oggi, $hh:$mm';
  final y = now.subtract(const Duration(days: 1));
  if (d.year == y.year && d.month == y.month && d.day == y.day) return 'Ieri, $hh:$mm';
  return '${d.day} ${kMesi[d.month - 1]} ${d.year}';
}
