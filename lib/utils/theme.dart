import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const navy = Color(0xFF0C1824); // darkest bg
  static const navyLight = Color(0xFF0F2035); // app bar / bottom nav
  static const navyCard = Color(0xFF132030); // card / chip bg
  static const amber = Color(0xFFE8A020); // gold stars & button
  static const amberLight = Color(0xFFF5C842);
  static const white = Color(0xFFFFFFFF);
  static const offWhite = Color(0xFFE8EFF5); // name text
  static const grey = Color(0xFF6A7F92); // muted labels
  static const greyLight = Color(0xFF9DB0C0); // secondary text
  static const chipBorder = Color(0xFF2C4560); // borders
  static const divider = Color(0xFF1A2E42); // row dividers
  static const success = Color(0xFF27AE60);
  static const error = Color(0xFFE74C3C);
}

/// Semantic, theme-aware color getters. Use these instead of hardcoded AppColors
/// in widgets so they adapt to light / dark mode automatically.
extension AppThemeX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  // Structural backgrounds
  Color get bg => isDark ? AppColors.navy : const Color(0xFFF0F4F8);
  Color get navBg => isDark ? AppColors.navyLight : Colors.white;
  Color get cardBg => isDark ? AppColors.navyCard : Colors.white;

  // Borders & dividers
  Color get border => isDark ? AppColors.chipBorder : const Color(0xFFDDE3EA);
  Color get rowDivider =>
      isDark ? AppColors.divider : const Color(0xFFECF0F5);

  // Text
  Color get primaryText =>
      isDark ? AppColors.offWhite : const Color(0xFF1A2C3D);
  Color get brightText => isDark ? AppColors.white : const Color(0xFF0C1824);
  Color get secondaryText =>
      isDark ? AppColors.grey : const Color(0xFF6A7F92);
  Color get tertiaryText =>
      isDark ? AppColors.greyLight : const Color(0xFF4A6070);
}

class AppTheme {
  static ThemeData get theme {
    final base = ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.navy,
      colorScheme: const ColorScheme(
        brightness: Brightness.dark,
        primary: AppColors.amber,
        onPrimary: AppColors.navy,
        secondary: AppColors.amberLight,
        onSecondary: AppColors.navy,
        surface: AppColors.navyCard,
        onSurface: AppColors.white,
        error: AppColors.error,
        onError: AppColors.white,
      ),
      textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
        bodyLarge: GoogleFonts.inter(color: AppColors.offWhite, fontSize: 15),
        bodyMedium: GoogleFonts.inter(color: AppColors.greyLight, fontSize: 14),
        bodySmall: GoogleFonts.inter(color: AppColors.grey, fontSize: 12),
        titleLarge: GoogleFonts.inter(
            color: AppColors.white, fontWeight: FontWeight.w600, fontSize: 17),
        labelSmall: GoogleFonts.inter(color: AppColors.grey, fontSize: 11),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.navyLight,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.inter(
          color: AppColors.white,
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.navyCard,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.navyCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.chipBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.chipBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.amber, width: 1.5),
        ),
        hintStyle: const TextStyle(color: AppColors.grey, fontSize: 14),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.amber,
          foregroundColor: AppColors.navy,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle:
              GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      dividerColor: AppColors.divider,
      dividerTheme:
          const DividerThemeData(color: AppColors.divider, thickness: 1),
    );
  }

  static ThemeData get lightTheme {
    final base = ThemeData(
      brightness: Brightness.light,
      useMaterial3: true,
    );

    return base.copyWith(
      scaffoldBackgroundColor: const Color(0xFFF0F4F8),
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: AppColors.amber,
        onPrimary: Colors.white,
        secondary: AppColors.amberLight,
        onSecondary: Colors.white,
        surface: Colors.white,
        onSurface: Color(0xFF1A2C3D),
        error: AppColors.error,
        onError: Colors.white,
      ),
      textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
        bodyLarge:
            GoogleFonts.inter(color: const Color(0xFF1A2C3D), fontSize: 15),
        bodyMedium:
            GoogleFonts.inter(color: const Color(0xFF4A6070), fontSize: 14),
        bodySmall:
            GoogleFonts.inter(color: const Color(0xFF6A7F92), fontSize: 12),
        titleLarge: GoogleFonts.inter(
            color: const Color(0xFF0C1824),
            fontWeight: FontWeight.w600,
            fontSize: 17),
        labelSmall:
            GoogleFonts.inter(color: const Color(0xFF6A7F92), fontSize: 11),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.inter(
          color: const Color(0xFF0C1824),
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
        iconTheme: const IconThemeData(color: Color(0xFF0C1824)),
      ),
      cardTheme: const CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFDDE3EA)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFDDE3EA)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.amber, width: 1.5),
        ),
        hintStyle:
            const TextStyle(color: Color(0xFF9DB0C0), fontSize: 14),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.amber,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle:
              GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      dividerColor: const Color(0xFFECF0F5),
      dividerTheme: const DividerThemeData(
          color: Color(0xFFECF0F5), thickness: 1),
    );
  }
}
