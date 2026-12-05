import 'package:flutter/material.dart';

/// Palette e stili dell'interfaccia "studio" di Pictura.
class Studio {
  static const Color bg = Color(0xFF2A292D); // fondo attorno al foglio
  static const Color bgDeep = Color(0xFF1B1A1E);
  static const Color panel = Color(0xFF1F1F23); // pannelli flottanti
  static const Color panelSolid = Color(0xFF222226);
  static const Color raised = Color(0xFF2E2E33);
  static const Color line = Color(0x1FFFFFFF);
  static const Color text = Color(0xF2FFFFFF);
  static const Color textDim = Color(0x99FFFFFF);
  static const Color textFaint = Color(0x61FFFFFF);
  static const Color accent = Color(0xFFFF8A3D);
  static const Color accentSoft = Color(0x33FF8A3D);
  static const Color paper = Color(0xFFF7F3EC);

  static BoxDecoration panelDecoration({double radius = 18}) => BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: line),
        boxShadow: const [
          BoxShadow(color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 10)),
          BoxShadow(color: Color(0x33000000), blurRadius: 4, offset: Offset(0, 1)),
        ],
      );

  static const TextStyle label = TextStyle(
    color: textDim,
    fontSize: 11.5,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
  );

  static const TextStyle body = TextStyle(color: text, fontSize: 13.5, fontWeight: FontWeight.w500);
  static const TextStyle title = TextStyle(color: text, fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 0.2);

  static ThemeData theme() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        brightness: Brightness.dark,
      ).copyWith(
        primary: accent,
        onPrimary: const Color(0xFF2A1200),
        surface: panelSolid,
        onSurface: text,
      ),
    );
    return base.copyWith(
      scaffoldBackgroundColor: bgDeep,
      dialogTheme: const DialogThemeData(
        backgroundColor: panelSolid,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(22))),
      ),
      popupMenuTheme: const PopupMenuThemeData(
        color: panelSolid,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
        textStyle: body,
      ),
      sliderTheme: base.sliderTheme.copyWith(
        activeTrackColor: accent,
        inactiveTrackColor: const Color(0x33FFFFFF),
        thumbColor: Colors.white,
        overlayColor: accentSoft,
        trackHeight: 3,
      ),
      tooltipTheme: const TooltipThemeData(
        waitDuration: Duration(milliseconds: 500),
        decoration: BoxDecoration(color: Color(0xEE000000), borderRadius: BorderRadius.all(Radius.circular(8))),
        textStyle: TextStyle(color: Colors.white, fontSize: 12),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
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
      decoration: BoxDecoration(color: const Color(0x14FFFFFF), borderRadius: BorderRadius.circular(20)),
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
