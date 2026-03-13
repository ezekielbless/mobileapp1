import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const primary     = Color(0xFF1A1A2E);
  static const secondary   = Color(0xFFD4AF37);
  static const background  = Color(0xFF0F0F1A);
  static const surface     = Color(0xFF1E1E30);
  static const textLight   = Color(0xFFFFFFFF);
  static const textMedium  = Color(0xFF9E9E9E);
  static const error       = Color(0xFFE53935);
  static const success     = Color(0xFF43A047);

  static Color statusColor(String status) {
    switch (status) {
      case 'Approved':    return const Color(0xFF43A047);
      case 'Rejected':    return const Color(0xFFE53935);
      case 'In Progress': return const Color(0xFF1E88E5);
      case 'Completed':   return const Color(0xFF8E24AA);
      default:            return const Color(0xFFE65100);
    }
  }
}

class AppTheme {
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.dark(
      primary:   AppColors.secondary,
      secondary: AppColors.secondary,
      surface:   AppColors.surface,
      error:     AppColors.error,
    ),
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.playfairDisplay(
        color: AppColors.secondary, fontSize: 20, fontWeight: FontWeight.bold),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.primary,
      selectedItemColor: AppColors.secondary,
      unselectedItemColor: Colors.white38,
      type: BottomNavigationBarType.fixed,
    ),
    textTheme: TextTheme(
      headlineMedium: GoogleFonts.playfairDisplay(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
      bodyLarge:      GoogleFonts.lato(color: Colors.white, fontSize: 16),
      bodyMedium:     GoogleFonts.lato(color: AppColors.textMedium, fontSize: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.secondary,
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: GoogleFonts.lato(fontWeight: FontWeight.bold, fontSize: 15),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      // isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border:        OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white12)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.secondary)),
      labelStyle: const TextStyle(color: AppColors.textMedium, fontSize: 13),
      hintStyle:  const TextStyle(color: AppColors.textMedium, fontSize: 13),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.white10)),
    ),
  );
}
