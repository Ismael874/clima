import 'package:flutter/material.dart';

/// Paleta sobria inspirada en el cielo: noche (azul profundo + ámbar lunar)
/// y día (azul cielo + sol).
class AppTheme {
  AppTheme._();

  static const noche = Color(0xFF0B1026);
  static const nocheSuperficie = Color(0xFF151C3D);
  static const lunar = Color(0xFFFFC857);
  static const nebulosa = Color(0xFF8EA8FF);

  static const diaFondo = Color(0xFFF2F6FC);
  static const diaCielo = Color(0xFF1E5AA8);

  static ThemeData oscuro() {
    final scheme = ColorScheme.fromSeed(
      seedColor: nebulosa,
      brightness: Brightness.dark,
    ).copyWith(
      primary: nebulosa,
      onPrimary: noche,
      secondary: lunar,
      onSecondary: noche,
      surface: noche,
      surfaceContainerLowest: const Color(0xFF080C1E),
      surfaceContainerLow: const Color(0xFF11173A),
      surfaceContainer: nocheSuperficie,
      surfaceContainerHigh: const Color(0xFF1C2450),
      surfaceContainerHighest: const Color(0xFF242E5E),
    );
    return _base(scheme);
  }

  static ThemeData claro() {
    final scheme = ColorScheme.fromSeed(
      seedColor: diaCielo,
      brightness: Brightness.light,
    ).copyWith(
      primary: diaCielo,
      secondary: const Color(0xFFE0A100),
      surface: diaFondo,
    );
    return _base(scheme);
  }

  static ThemeData _base(ColorScheme scheme) => ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: scheme.surface,
        appBarTheme: AppBarTheme(
          backgroundColor: scheme.surface,
          foregroundColor: scheme.onSurface,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: scheme.surfaceContainer,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: scheme.surfaceContainerHigh,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        // Botones grandes: más fáciles de tocar en campo (frío, guantes, prisa).
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(64, 52),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(64, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      );
}
