import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const Color primary = Color(0xFF0891B2);
  static const Color softCyan = Color(0xFFE6F6FA);
  static const Color deepNavy = Color(0xFF0F2530);
  static const Color error = Color(0xFFE5484D);
  static const Color snackbarAmber = Color(0xFFF59E0B);
  static const Color white = Color(0xFFFFFFFF);

  static const Color lightReadCard = Color(0xFFF8FAFC);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightMuted = Color(0xFF64748B);
  static const Color lightReadText = Color(0xFF94A3B8);
  static const Color lightSkeletonBase = Color(0xFFE2E8F0);
  static const Color lightSkeletonHi = Color(0xFFF1F5F9);
  static const Color lightErrorBg = Color(0xFFFDECEC);

  static const Color darkScaffold = Color(0xFF0B171E);
  static const Color darkCard = Color(0xFF12232D);
  static const Color darkReadCard = Color(0xFF0E1C24);
  static const Color darkSoftCyan = Color(0xFF103542);
  static const Color darkText = Color(0xFFF1F5F9);
  static const Color darkMuted = Color(0xFF94A3B8);
  static const Color darkReadText = Color(0xFF64748B);
  static const Color darkBorder = Color(0xFF1E3746);
  static const Color darkSkeletonBase = Color(0xFF182C38);
  static const Color darkSkeletonHi = Color(0xFF223C4C);
  static const Color darkErrorBg = Color(0xFF3A1D22);

  /// Maps dark charcoal (#231F20) pixels in ms_logo.png to darkText (#F1F5F9)
  /// while keeping the vivid red (#EB2026) clock/check accent intact.
  static const ColorFilter darkLogoFilter = ColorFilter.matrix(<double>[
    0,
    0,
    0,
    0,
    241,
    -1,
    0,
    0,
    0,
    280,
    -1,
    0,
    0,
    0,
    284,
    0,
    0,
    0,
    1,
    0,
  ]);
}

abstract final class AppSpacing {
  static double get s8 => 8.w;
  static double get s12 => 12.w;
  static double get s16 => 16.w;
  static double get s24 => 24.w;

  static SizedBox get v4 => SizedBox(height: 4.h);
  static SizedBox get v8 => SizedBox(height: 8.h);
  static SizedBox get v10 => SizedBox(height: 10.h);
  static SizedBox get v12 => SizedBox(height: 12.h);
  static SizedBox get v16 => SizedBox(height: 16.h);
  static SizedBox get v24 => SizedBox(height: 24.h);

  static SizedBox get h4 => SizedBox(width: 4.w);
  static SizedBox get h8 => SizedBox(width: 8.w);
  static SizedBox get h12 => SizedBox(width: 12.w);
}
