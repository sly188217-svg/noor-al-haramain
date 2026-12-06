import 'package:flutter/material.dart';

class AppTheme {
  // 🎨 الألوان الأساسية للتطبيق (هوية بصرية فاخرة)
  static const Color bgDark = Color(0xFF0A1128); // كحلي ملكي داكن جداً
  static const Color surface = Color(0xFF1C2541); // كحلي فاتح
  static const Color gold = Color(0xFFD4AF37); // ذهبي فاخر
  static const Color goldLight = Color(0xFFF3E5AB);
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFFB0BEC5);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDark,
      primaryColor: gold,
      colorScheme: const ColorScheme.dark(
        primary: gold,
        secondary: goldLight,
        surface: surface,
        onPrimary: bgDark,
        onSurface: textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: gold),
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontFamily: 'Amiri',
          fontWeight: FontWeight.bold,
        ),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: textPrimary, fontFamily: 'Amiri'),
        bodyMedium: TextStyle(color: textPrimary, fontFamily: 'Amiri'),
        titleLarge: TextStyle(color: gold, fontFamily: 'Amiri', fontWeight: FontWeight.bold),
        titleMedium: TextStyle(color: textPrimary, fontFamily: 'Amiri'),
      ),
      dividerTheme: const DividerThemeData(color: Colors.white12, thickness: 1),
    );
  }
}
