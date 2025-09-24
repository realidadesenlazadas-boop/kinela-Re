import 'package:flutter/material.dart';

/// Tema negro + azul neón (Material 3) — FIX: usa CardThemeData en lugar de CardTheme
ThemeData buildDarkTheme() {
  const neon = Color(0xFF00D1FF);
  const nearBlack = Color(0xFF0A0A0A);

  final scheme = ColorScheme.fromSeed(
    seedColor: neon,
    brightness: Brightness.dark,
  ).copyWith(
    primary: neon,
    onPrimary: Colors.black,
    surface: nearBlack,    surfaceContainerLowest: const Color(0xFF121212),
    surfaceContainer: const Color(0xFF141414),
    surfaceContainerHigh: const Color(0xFF161616),
    surfaceContainerHighest: const Color(0xFF181818),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.background,
    appBarTheme: AppBarTheme(      foregroundColor: scheme.onSurface,
      centerTitle: true,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLowest,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.primary),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(        foregroundColor: scheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,      contentTextStyle: TextStyle(color: scheme.onInverseSurface),
    ),
    // 🔧 FIX: aquí va CardThemeData (no CardTheme)
    cardTheme: CardThemeData(
      color: scheme.surfaceContainer,
      elevation: 0,
      margin: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
  );
}
