import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.flagGreen,
      primary: AppColors.flagGreen,
      secondary: AppColors.eagleGold,
      error: AppColors.starRed,
      surface: AppColors.offWhite,
      brightness: Brightness.light,
    );

    // نظام طباعة مزدوج مقصود: Cairo (هندسي/بارز) للعناوين، Tajawal (إنساني/واضح)
    // للنصوص — بصمة طباعية عربية مميزة بدل خط النظام الافتراضي.
    final baseTextTheme = GoogleFonts.tajawalTextTheme();
    final displayTextTheme = GoogleFonts.cairoTextTheme();

    final textTheme = baseTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge?.copyWith(fontWeight: FontWeight.w800),
      displayMedium: displayTextTheme.displayMedium?.copyWith(fontWeight: FontWeight.w800),
      displaySmall: displayTextTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700),
      headlineLarge: displayTextTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w800),
      headlineMedium: displayTextTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
      headlineSmall: displayTextTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
      titleLarge: displayTextTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: displayTextTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.offWhite,
      textTheme: textTheme,
      fontFamily: GoogleFonts.tajawal().fontFamily,

      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.deepGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.cairo(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
        iconTheme: const IconThemeData(color: AppColors.eagleGold),
      ),

      tabBarTheme: const TabBarThemeData(
        labelColor: AppColors.eagleGold,
        unselectedLabelColor: Colors.white70,
        indicatorColor: AppColors.eagleGold,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
      ),

      cardTheme: CardThemeData(
        elevation: 2,
        shadowColor: AppColors.flagGreen.withValues(alpha: 0.15),
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.flagGreen, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.flagGreen,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.starRed,
          side: const BorderSide(color: AppColors.starRed, width: 1.5),
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.starRed),
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.eagleGold,
        foregroundColor: AppColors.deepGreen,
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      dividerTheme: const DividerThemeData(color: Color(0xFFE0E0E0)),
    );
  }
}
