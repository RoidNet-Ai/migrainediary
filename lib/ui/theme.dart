import 'package:flutter/material.dart';

/// One palette, one typeface, one scale.
///
/// The app is read at 3 a.m. with a headache, so contrast is high, sizes are
/// deliberate rather than default, and nothing pulses or animates on its own.
const Color _seed = Color(0xFF2B4A73);
const Color _surfaceTint = Color(0xFFF4F6FA);
const Color accentCoral = Color(0xFFE06C5F);

/// Background for the deep-blue cards that carry white text (home hero,
/// MIDAS result, onboarding art). In dark mode scheme.primary is a pale
/// blue, so white text on it is unreadable; use a deep navy there.
/// Light mode is unchanged.
Color heroCardColor(ColorScheme scheme) =>
    scheme.brightness == Brightness.dark
        ? const Color(0xFF1D3557)
        : scheme.primary;

/// Spacing steps. Every gap in the app comes from here.
class Gap {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

TextTheme _scale(TextTheme base, ColorScheme scheme) {
  TextStyle t(double size, FontWeight weight, {double? height, Color? color}) =>
      TextStyle(
        fontFamily: 'Almarai',
        fontSize: size,
        fontWeight: weight,
        height: height,
        color: color ?? scheme.onSurface,
        letterSpacing: size >= 24 ? -0.4 : 0,
      );
  return base.copyWith(
    displayLarge: t(44, FontWeight.w800, height: 1.05),
    displayMedium: t(36, FontWeight.w800, height: 1.1),
    displaySmall: t(30, FontWeight.w700, height: 1.15),
    headlineMedium: t(26, FontWeight.w700, height: 1.2),
    headlineSmall: t(22, FontWeight.w700, height: 1.25),
    titleLarge: t(19, FontWeight.w700, height: 1.3),
    titleMedium: t(16, FontWeight.w700, height: 1.35),
    titleSmall: t(14, FontWeight.w700, height: 1.35),
    bodyLarge: t(15, FontWeight.w400, height: 1.55),
    bodyMedium: t(14, FontWeight.w400, height: 1.55),
    bodySmall: t(12.5, FontWeight.w400, height: 1.5, color: scheme.onSurfaceVariant),
    labelLarge: t(15, FontWeight.w700, height: 1.2),
    labelMedium: t(12.5, FontWeight.w600, height: 1.2),
  );
}

ThemeData buildTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: _seed,
    brightness: brightness,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Almarai',
    scaffoldBackgroundColor:
        brightness == Brightness.light ? _surfaceTint : scheme.surface,
  );
  final text = _scale(base.textTheme, scheme);
  return base.copyWith(
    textTheme: text,
    primaryTextTheme: text,
    appBarTheme: AppBarTheme(
      backgroundColor:
          brightness == Brightness.light ? _surfaceTint : scheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge,
      iconTheme: IconThemeData(color: scheme.onSurfaceVariant, size: 24),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: brightness == Brightness.light ? Colors.white : scheme.surfaceContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      margin: EdgeInsets.zero,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        // A real minimum, not Size.fromHeight: an infinite minimum width
        // asserts inside a Row, an Align or a dialog action row. Screens that
        // want a full-width button wrap it in SizedBox(width: double.infinity).
        minimumSize: const Size(64, 60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: text.labelLarge?.copyWith(fontSize: 17),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: text.labelLarge,
      ),
    ),
    // Chips are read at a glance and tapped with a thumb while a headache is
    // happening, so the contrast is set here rather than left to the seed
    // colour's defaults, which render a nearly invisible label.
    chipTheme: ChipThemeData(
      labelStyle: text.labelMedium?.copyWith(color: scheme.onSurface),
      secondaryLabelStyle:
          text.labelMedium?.copyWith(color: scheme.onPrimaryContainer),
      backgroundColor: scheme.surfaceContainerHighest,
      selectedColor: scheme.primaryContainer,
      side: BorderSide(color: scheme.outlineVariant),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      filled: true,
      fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
    ),
    dividerTheme: DividerThemeData(
      space: 1,
      thickness: 1,
      color: scheme.outlineVariant.withValues(alpha: 0.6),
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: Gap.l),
    ),
  );
}
