import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppColors {
  static const mediterraneanBlue = Color(0xFF0B57A4);
  static const deepBlue = Color(0xFF073A73);
  static const terracotta = Color(0xFFC96A3D);
  static const sand = Color(0xFFF3E7D6);
  static const olive = Color(0xFF6F7F43);
  static const ivory = Color(0xFFFFFBF6);
  static const mist = Color(0xFFF5F7FB);
  static const ink = Color(0xFF17324D);
  static const coral = Color(0xFFE7956D);
}

class AppTheme {
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.mediterraneanBlue,
      brightness: Brightness.light,
      primary: AppColors.mediterraneanBlue,
      secondary: AppColors.terracotta,
      surface: Colors.white,
    );

    final baseText = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.light().textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.ivory,
      textTheme: baseText.copyWith(
        displayLarge: GoogleFonts.playfairDisplay(
          color: AppColors.deepBlue,
          fontWeight: FontWeight.w700,
          fontSize: 34,
        ),
        displayMedium: GoogleFonts.playfairDisplay(
          color: AppColors.deepBlue,
          fontWeight: FontWeight.w700,
          fontSize: 28,
        ),
        titleLarge: baseText.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.deepBlue,
        ),
        titleMedium: baseText.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
        bodyLarge: baseText.bodyLarge?.copyWith(
          color: AppColors.ink,
          height: 1.5,
        ),
        bodyMedium: baseText.bodyMedium?.copyWith(
          color: AppColors.ink.withOpacity(0.86),
          height: 1.45,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.ivory,
        foregroundColor: AppColors.deepBlue,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: baseText.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
          color: AppColors.deepBlue,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: AppColors.deepBlue.withOpacity(0.06),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        hintStyle: baseText.bodyMedium?.copyWith(
          color: AppColors.ink.withOpacity(0.45),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: AppColors.deepBlue.withOpacity(0.08),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: AppColors.mediterraneanBlue,
            width: 1.2,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.sand,
        labelTextStyle: MaterialStatePropertyAll(
          baseText.labelMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.mediterraneanBlue,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: baseText.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.mediterraneanBlue,
          minimumSize: const Size.fromHeight(56),
          side: BorderSide(
            color: AppColors.mediterraneanBlue.withOpacity(0.2),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: baseText.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: AppColors.deepBlue,
        side: BorderSide(
          color: AppColors.deepBlue.withOpacity(0.08),
        ),
        labelStyle: baseText.bodySmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      dividerColor: AppColors.deepBlue.withOpacity(0.08),
    );
  }
}
