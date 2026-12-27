import 'package:material_ui/material_ui.dart';

/// Exact Soft Neumorphic color palette derived from the reference reel.
/// Light Mode: warm stone off-white (#E8E6E2) with bright top-left highlight
/// and warm taupe bottom-right shadow.
/// Dark Mode: deep matte charcoal (#1B1D21) with cool graphite highlight
/// and deep obsidian bottom-right shadow.
@immutable
class SoftPalette {
  const SoftPalette({
    required this.isDark,
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.recessed,
    required this.highlight,
    required this.shadow,
    required this.innerHighlight,
    required this.innerShadow,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentSoft,
    required this.success,
    required this.warning,
    required this.divider,
    required this.cardBorder,
  });

  final bool isDark;
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color recessed;
  final Color highlight;
  final Color shadow;
  final Color innerHighlight;
  final Color innerShadow;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color accentSoft;
  final Color success;
  final Color warning;
  final Color divider;
  final Color cardBorder;

  static const SoftPalette light = SoftPalette(
    isDark: false,
    background: Color(0xFFE7E5E0),
    surface: Color(0xFFEAE8E3),
    surfaceElevated: Color(0xFFEEECE7),
    recessed: Color(0xFFDCD9D3),
    highlight: Color(0xFFFFFFFF),
    shadow: Color(0xFFC4C0B8),
    innerHighlight: Color(0xF5FFFFFF),
    innerShadow: Color(0xFFB9B4AA),
    textPrimary: Color(0xFF1E1E1D),
    textSecondary: Color(0xFF6B6964),
    textMuted: Color(0xFF94918B),
    accent: Color(0xFFEB5234),
    accentSoft: Color(0x1FEB5234),
    success: Color(0xFF2E9B6E),
    warning: Color(0xFFD98A2B),
    divider: Color(0xFFD2CEC7),
    cardBorder: Color(0x66FFFFFF),
  );

  static const SoftPalette dark = SoftPalette(
    isDark: true,
    background: Color(0xFF1A1C20),
    surface: Color(0xFF1E2025),
    surfaceElevated: Color(0xFF23262C),
    recessed: Color(0xFF141519),
    highlight: Color(0xFF2B2E35),
    shadow: Color(0xFF0C0D10),
    innerHighlight: Color(0xFF2C2F37),
    innerShadow: Color(0xFF0A0B0E),
    textPrimary: Color(0xFFF3F3F5),
    textSecondary: Color(0xFFA9ADB7),
    textMuted: Color(0xFF868A96),
    accent: Color(0xFFEF593B),
    accentSoft: Color(0x28EF593B),
    success: Color(0xFF42B886),
    warning: Color(0xFFE8A44A),
    divider: Color(0xFF2A2D34),
    cardBorder: Color(0x14FFFFFF),
  );

  static SoftPalette lerp(SoftPalette a, SoftPalette b, double t) {
    return SoftPalette(
      isDark: t > 0.5 ? b.isDark : a.isDark,
      background: Color.lerp(a.background, b.background, t)!,
      surface: Color.lerp(a.surface, b.surface, t)!,
      surfaceElevated: Color.lerp(a.surfaceElevated, b.surfaceElevated, t)!,
      recessed: Color.lerp(a.recessed, b.recessed, t)!,
      highlight: Color.lerp(a.highlight, b.highlight, t)!,
      shadow: Color.lerp(a.shadow, b.shadow, t)!,
      innerHighlight: Color.lerp(a.innerHighlight, b.innerHighlight, t)!,
      innerShadow: Color.lerp(a.innerShadow, b.innerShadow, t)!,
      textPrimary: Color.lerp(a.textPrimary, b.textPrimary, t)!,
      textSecondary: Color.lerp(a.textSecondary, b.textSecondary, t)!,
      textMuted: Color.lerp(a.textMuted, b.textMuted, t)!,
      accent: Color.lerp(a.accent, b.accent, t)!,
      accentSoft: Color.lerp(a.accentSoft, b.accentSoft, t)!,
      success: Color.lerp(a.success, b.success, t)!,
      warning: Color.lerp(a.warning, b.warning, t)!,
      divider: Color.lerp(a.divider, b.divider, t)!,
      cardBorder: Color.lerp(a.cardBorder, b.cardBorder, t)!,
    );
  }

  static SoftPalette of(BuildContext context) {
    final provider =
        context.dependOnInheritedWidgetOfExactType<SoftPaletteScope>();
    return provider?.palette ??
        (Theme.of(context).brightness == Brightness.dark ? dark : light);
  }
}

class SoftPaletteScope extends InheritedWidget {
  const SoftPaletteScope({
    super.key,
    required this.palette,
    required super.child,
  });

  final SoftPalette palette;

  @override
  bool updateShouldNotify(SoftPaletteScope oldWidget) =>
      palette.isDark != oldWidget.palette.isDark ||
      palette.background != oldWidget.palette.background;
}

ThemeData buildSoftTheme(SoftPalette p) {
  final brightness = p.isDark ? Brightness.dark : Brightness.light;
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: p.background,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: p.accent,
      onPrimary: Colors.white,
      secondary: p.textPrimary,
      onSecondary: p.surface,
      error: const Color(0xFFD93F3F),
      onError: Colors.white,
      surface: p.surface,
      onSurface: p.textPrimary,
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
  );

  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      headlineLarge: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.9,
        height: 1.12,
        color: p.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        height: 1.15,
        color: p.textPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: p.textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: p.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: p.textPrimary,
      ),
      bodySmall: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: p.textSecondary,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: p.textMuted,
      ),
    ),
    dividerColor: p.divider,
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
  );
}
