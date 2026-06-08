import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppSpacing {
  AppSpacing._();
  static double get xs => 4.w;
  static double get base => 8.w;
  static double get sm => 12.w;
  static double get md => 20.w;
  static double get gutter => 24.w;
  static double get lg => 32.w;
  static double get xl => 48.w;
  static double get marginMobile => 16.w;
  static double get marginDesktop => 40.w;
}

class AppRadius {
  AppRadius._();
  static double get sm => 4.r;
  static double get base => 8.r;
  static double get md => 12.r;
  static double get lg => 16.r;
  static double get xl => 20.r; // standard cards and modals
  static double get full => 9999.r;
}

class AppShadows {
  AppShadows._();
  static List<BoxShadow> get level2 => [
    BoxShadow(
      color: Colors.black.withOpacity(0.04),
      offset: const Offset(0, 4),
      blurRadius: 12,
    ),
  ];
  static List<BoxShadow> get level3 => [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      offset: const Offset(0, 8),
      blurRadius: 24,
    ),
  ];
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        primaryContainer: AppColors.primaryContainer,
        onPrimaryContainer: AppColors.onPrimaryContainer,
        secondary: AppColors.secondary,
        onSecondary: AppColors.onSecondary,
        secondaryContainer: AppColors.secondaryContainer,
        onSecondaryContainer: AppColors.onSecondaryContainer,
        tertiary: AppColors.tertiary,
        onTertiary: AppColors.onTertiary,
        tertiaryContainer: AppColors.tertiaryContainer,
        onTertiaryContainer: AppColors.onTertiaryContainer,
        background: AppColors.background,
        onBackground: AppColors.darkSlate,
        surface: AppColors.surface,
        onSurface: AppColors.darkSlate,
        surfaceVariant: AppColors.surfaceContainerHigh,
        onSurfaceVariant: AppColors.textOnSurfaceVariant,
        outline: AppColors.outline,
        outlineVariant: AppColors.outlineVariant,
        error: AppColors.error,
        onError: AppColors.onError,
        errorContainer: AppColors.errorContainer,
        onErrorContainer: AppColors.onErrorContainer,
      ),
      scaffoldBackgroundColor: AppColors.background,
      cardTheme: CardThemeData(
        color: AppColors.surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: const BorderSide(color: Color(0x1F747878)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.secondary, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        hintStyle: TextStyle(
          color: AppColors.textOnSurfaceVariant.withOpacity(0.6),
          fontSize: 14.sp,
          fontFamily: GoogleFonts.workSans().fontFamily,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          textStyle: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14.sp,
            fontFamily: GoogleFonts.workSans().fontFamily,
          ),
        ),
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.manrope(
          fontSize: 48.sp,
          fontWeight: FontWeight.w800,
          height: 1.16,
          letterSpacing: -0.02,
          color: AppColors.darkSlate,
        ),
        headlineLarge: GoogleFonts.manrope(
          fontSize: 32.sp,
          fontWeight: FontWeight.w700,
          height: 1.25,
          color: AppColors.darkSlate,
        ),
        headlineMedium: GoogleFonts.manrope(
          fontSize: 24.sp,
          fontWeight: FontWeight.w700,
          height: 1.33,
          color: AppColors.darkSlate,
        ),
        titleLarge: GoogleFonts.manrope(
          fontSize: 20.sp,
          fontWeight: FontWeight.w600,
          height: 1.4,
          color: AppColors.darkSlate,
        ),
        bodyLarge: GoogleFonts.workSans(
          fontSize: 16.sp,
          fontWeight: FontWeight.w400,
          height: 1.5,
          color: AppColors.darkSlate,
        ),
        bodyMedium: GoogleFonts.workSans(
          fontSize: 14.sp,
          fontWeight: FontWeight.w400,
          height: 1.42,
          color: AppColors.darkSlate,
        ),
        labelLarge: GoogleFonts.workSans(
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
          height: 1.33,
          letterSpacing: 0.05,
          color: AppColors.darkSlate,
        ),
      ),
    );
  }
}
