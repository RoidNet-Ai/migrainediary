import 'package:flutter/material.dart';

/// One palette, one typeface. Calm and clinical: the app is read at 3 a.m. with
/// a headache, so contrast is high and nothing pulses or animates on its own.
const Color _seed = Color(0xFF2F4A6D);
const Color _surfaceTint = Color(0xFFF6F7FA);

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
  return base.copyWith(
    textTheme: base.textTheme.apply(fontFamily: 'Almarai'),
    appBarTheme: AppBarTheme(
      backgroundColor:
          brightness == Brightness.light ? _surfaceTint : scheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Almarai',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: brightness == Brightness.light ? Colors.white : scheme.surfaceContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: EdgeInsets.zero,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(
          fontFamily: 'Almarai',
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      labelStyle: const TextStyle(fontFamily: 'Almarai', fontSize: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      filled: true,
    ),
    dividerTheme: const DividerThemeData(space: 1, thickness: 1),
  );
}
