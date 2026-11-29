import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:servilink/core/theme/app_colors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.surface,
      error: AppColors.error,
      brightness: Brightness.light,
    );
    final baseTextTheme = ThemeData.light().textTheme;
    final appTextTheme = baseTextTheme.copyWith(
      displayLarge: GoogleFonts.poppins(textStyle: baseTextTheme.displayLarge),
      displayMedium: GoogleFonts.poppins(
        textStyle: baseTextTheme.displayMedium,
      ),
      displaySmall: GoogleFonts.poppins(textStyle: baseTextTheme.displaySmall),
      headlineLarge: GoogleFonts.poppins(
        textStyle: baseTextTheme.headlineLarge,
      ),
      headlineMedium: GoogleFonts.poppins(
        textStyle: baseTextTheme.headlineMedium,
      ),
      headlineSmall: GoogleFonts.poppins(
        textStyle: baseTextTheme.headlineSmall,
      ),
      bodyLarge: GoogleFonts.poppins(textStyle: baseTextTheme.bodyLarge),
      bodyMedium: GoogleFonts.poppins(textStyle: baseTextTheme.bodyMedium),
      bodySmall: GoogleFonts.poppins(textStyle: baseTextTheme.bodySmall),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: GoogleFonts.poppins().fontFamily,
      textTheme: appTextTheme,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      appBarTheme: const AppBarTheme(centerTitle: true),
    );
  }
}
