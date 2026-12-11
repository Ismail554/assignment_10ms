import 'package:assignment/core/theme/app_colors.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static ThemeData light(Locale locale) {
    const scheme = ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.softCyan,
      onPrimaryContainer: AppColors.deepNavy,
      tertiary: AppColors.snackbarAmber,
      surface: AppColors.white,
      surfaceContainerLow: AppColors.lightReadCard,
      surfaceContainerHigh: AppColors.lightSkeletonHi,
      surfaceContainerHighest: AppColors.lightSkeletonBase,
      onSurface: AppColors.deepNavy,
      onSurfaceVariant: AppColors.lightMuted,
      outline: AppColors.lightReadText,
      outlineVariant: AppColors.lightBorder,
      error: AppColors.error,
      onError: AppColors.white,
      errorContainer: AppColors.lightErrorBg,
      inverseSurface: AppColors.deepNavy,
      onInverseSurface: AppColors.white,
    );
    return _buildTheme(locale: locale, scheme: scheme);
  }

  static ThemeData dark(Locale locale) {
    const scheme = ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.darkSoftCyan,
      onPrimaryContainer: AppColors.darkText,
      tertiary: AppColors.snackbarAmber,
      surface: AppColors.darkCard,
      surfaceContainerLow: AppColors.darkReadCard,
      surfaceContainerHigh: AppColors.darkSkeletonHi,
      surfaceContainerHighest: AppColors.darkSkeletonBase,
      onSurface: AppColors.darkText,
      onSurfaceVariant: AppColors.darkMuted,
      outline: AppColors.darkReadText,
      outlineVariant: AppColors.darkBorder,
      error: AppColors.error,
      onError: AppColors.white,
      errorContainer: AppColors.darkErrorBg,
      inverseSurface: AppColors.deepNavy,
      onInverseSurface: AppColors.white,
    );
    return _buildTheme(locale: locale, scheme: scheme, scaffoldColor: AppColors.darkScaffold);
  }

  static ThemeData _buildTheme({required Locale locale, required ColorScheme scheme, Color? scaffoldColor}) {
    final textTheme = _buildTextTheme(locale, scheme.onSurface, scheme.onSurfaceVariant);
    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      scaffoldBackgroundColor: scaffoldColor ?? scheme.surface,
      colorScheme: scheme,
      textTheme: textTheme,
      dividerColor: scheme.outlineVariant,
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: scheme.onInverseSurface),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      ),
    );
  }

  static TextTheme _buildTextTheme(Locale locale, Color primaryText, Color secondaryText) {
    final isBangla = locale.languageCode == 'bn';
    TextStyle style(double size, FontWeight weight, Color color, double height, {double? letterSpacing}) {
      final base = TextStyle(
        fontSize: size.sp,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
      return isBangla ? GoogleFonts.notoSansBengali(textStyle: base) : GoogleFonts.inter(textStyle: base);
    }

    return TextTheme(
      headlineSmall: style(22, FontWeight.w700, primaryText, 1.25, letterSpacing: -0.3),
      titleMedium: style(15, FontWeight.w700, primaryText, 1.35),
      bodyMedium: style(13.5, FontWeight.w400, secondaryText, 1.5),
      bodySmall: style(12, FontWeight.w400, secondaryText, 1.35),
      labelLarge: style(13.5, FontWeight.w600, primaryText, 1.2),
      labelMedium: style(12.5, FontWeight.w600, primaryText, 1.2),
    );
  }
}
