import 'package:flutter/material.dart';

class AppTheme {
  static const Color background = Color(0xFF0B1220);
  static const Color card = Color(0xFF111827);
  static const Color input = Color(0xFF1F2937);
  static const Color primary = Color(0xFF2563EB);
  static const Color green = Color(0xFF22C55E);
  static const Color textLight = Colors.white;
  static const Color textMuted = Color(0xFF9CA3AF);

  static ThemeData get darkTheme {
    return ThemeData(
      // Define o tema escuro geral do app
      brightness: Brightness.dark,

      // Cor padrão das telas
      scaffoldBackgroundColor: background,

      // Cor principal do sistema
      primaryColor: primary,

      // Estilo padrão da AppBar
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        centerTitle: true,
      ),

      // Estilo padrão dos textos
      textTheme: const TextTheme(
        titleLarge: TextStyle(
          color: textLight,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        bodyMedium: TextStyle(
          color: textMuted,
          fontSize: 14,
        ),
      ),
    );
  }
}