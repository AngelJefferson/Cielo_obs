import 'package:flutter/material.dart';

/// Paleta inspirada en el cielo: noche (oscuro) y día (claro).
class AppColors {
  AppColors._();

  // Noche
  static const Color nocheFondo = Color(0xFF0B1026);
  static const Color nocheTarjeta = Color(0xFF151B3B);
  static const Color nocheTexto = Color(0xFFE8ECFF);
  static const Color dorado = Color(0xFFF5C542); // estrellas
  static const Color azul = Color(0xFF5B8DEF);

  // Día
  static const Color diaFondo = Color(0xFFEAF4FF);
  static const Color diaTarjeta = Color(0xFFFFFFFF);
  static const Color diaTexto = Color(0xFF1B2440);
  static const Color diaPrimario = Color(0xFF2B59C3);
  static const Color naranja = Color(0xFFFF9F1C);
}

class AppTheme {
  AppTheme._();

  static ThemeData get noche => _construir(
        const ColorScheme.dark(
          primary: AppColors.dorado,
          onPrimary: AppColors.nocheFondo,
          secondary: AppColors.azul,
          onSecondary: Colors.white,
          surface: AppColors.nocheTarjeta,
          onSurface: AppColors.nocheTexto,
          surfaceContainerLow: AppColors.nocheTarjeta,
          surfaceContainerHighest: Color(0xFF222A52),
          error: Color(0xFFFF6B6B),
        ),
        AppColors.nocheFondo,
      );

  static ThemeData get dia => _construir(
        const ColorScheme.light(
          primary: AppColors.diaPrimario,
          onPrimary: Colors.white,
          secondary: AppColors.naranja,
          onSecondary: Colors.white,
          surface: AppColors.diaTarjeta,
          onSurface: AppColors.diaTexto,
          surfaceContainerLow: AppColors.diaTarjeta,
          surfaceContainerHighest: Color(0xFFD9E8FA),
          error: Color(0xFFD64545),
        ),
        AppColors.diaFondo,
      );

  static ThemeData _construir(ColorScheme cs, Color fondo) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: fondo,
      appBarTheme: AppBarTheme(
        backgroundColor: fondo,
        foregroundColor: cs.onSurface,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}
