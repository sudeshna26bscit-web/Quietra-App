import 'package:flutter/material.dart';

class QuietraColors {
  static const Color primary = Color(0xFF2F6F64);
  static const Color primaryDark = Color(0xFF1F4F47);
  static const Color primarySoft = Color(0xFFE1EFEA);
  static const Color background = Color(0xFFF7F5F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF0EDE6);
  static const Color border = Color(0xFFE3DED4);
  static const Color ink = Color(0xFF1D2927);
  static const Color inkMuted = Color(0xFF5D6D69);
  static const Color inkSubtle = Color(0xFF8A9894);

  // Calm semantic tones (non-confrontational)
  static const Color calm = Color(0xFF2F855A);
  static const Color calmSoft = Color(0xFFE4F4EB);
  static const Color amber = Color(0xFFC78A1B);
  static const Color amberSoft = Color(0xFFFAF0DA);
  static const Color coral = Color(0xFFC16254);
  static const Color coralSoft = Color(0xFFF8E5E2);
  static const Color slate = Color(0xFF4B6B7A);
  static const Color slateSoft = Color(0xFFE4EDF2);
}

class QuietraTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: QuietraColors.primary,
      brightness: Brightness.light,
      primary: QuietraColors.primary,
      onPrimary: Colors.white,
      primaryContainer: QuietraColors.primarySoft,
      onPrimaryContainer: QuietraColors.primaryDark,
      secondary: QuietraColors.slate,
      surface: QuietraColors.surface,
      onSurface: QuietraColors.ink,
      outline: QuietraColors.border,
      error: QuietraColors.coral,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: QuietraColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: QuietraColors.background,
        foregroundColor: QuietraColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: QuietraColors.ink,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardTheme(
        color: QuietraColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: QuietraColors.border, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: QuietraColors.surface,
        indicatorColor: QuietraColors.primarySoft,
        elevation: 0,
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? QuietraColors.primaryDark : QuietraColors.inkMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? QuietraColors.primaryDark : QuietraColors.inkMuted,
            size: 24,
          );
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: QuietraColors.primary,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: QuietraColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(color: QuietraColors.inkSubtle),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: QuietraColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: QuietraColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: QuietraColors.primary, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: QuietraColors.surface,
        selectedColor: QuietraColors.primarySoft,
        side: const BorderSide(color: QuietraColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: QuietraColors.ink,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: QuietraColors.border,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: QuietraColors.ink,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
