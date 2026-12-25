import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_colors.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light() => _build(AppColors.light);

  static ThemeData dark() => _build(AppColors.dark);

  static ThemeData _build(AppColors colors) {
    final scheme = colors.brightness == Brightness.light
        ? AppColors.lightScheme
        : AppColors.darkScheme;
    final radius = BorderRadius.circular(14.r);

    // Font sizes live in the typography *geometry* (ThemeData.textTheme only
    // carries colours until it is merged with it), so scale the Material 3
    // geometry via flutter_screenutil and let ThemeData merge the colours in.
    // The geometry styles use `inherit: false`, which would make ThemeData
    // keep them verbatim and drop the colour layer (rendering text in the
    // engine's default white), so they are converted to inheriting styles.
    final scaledText = _scaledTextTheme(_textScaleFactor());

    return ThemeData(
      useMaterial3: true,
      brightness: colors.brightness,
      colorScheme: scheme,
      extensions: [colors],
      scaffoldBackgroundColor: colors.background,
      textTheme: scaledText.apply(
        bodyColor: colors.textPrimary,
        displayColor: colors.textPrimary,
      ),
      primaryTextTheme: scaledText.apply(
        bodyColor: colors.onBrand,
        displayColor: colors.onBrand,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        surfaceTintColor: AppColors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18.r),
          side: BorderSide(color: colors.borderSubtle),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceMutedSubtle,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colors.borderFocused, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colors.danger, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: Size(64.w, 50.h),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: Size(64.w, 50.h),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18.r),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: colors.border),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22.r),
        ),
      ),
    );
  }

  /// The clamped text scale configured in ScreenUtilInit (`1.sp`).
  ///
  /// Before the first layout screenutil may still report a zero screen size,
  /// which makes `1.sp` evaluate to 0 and collapses every font size to 0
  /// (tripping Flutter's `fontSize > 0` assertions). Fall back to 1 until the
  /// scale is usable.
  static double _textScaleFactor() {
    try {
      final scale = 1.sp;
      if (scale.isFinite && scale > 0) return scale;
    } catch (_) {
      // ScreenUtil has not been configured yet.
    }
    return 1;
  }

  /// Material 3 text geometry scaled by [factor] and marked as inheriting so
  /// ThemeData merges its colour layer into it instead of being replaced.
  static TextTheme _scaledTextTheme(double factor) {
    final geometry = Typography.material2021().englishLike.apply(
      fontSizeFactor: factor,
    );
    TextStyle? inheriting(TextStyle? style) => style?.copyWith(inherit: true);

    return TextTheme(
      displayLarge: inheriting(geometry.displayLarge),
      displayMedium: inheriting(geometry.displayMedium),
      displaySmall: inheriting(geometry.displaySmall),
      headlineLarge: inheriting(geometry.headlineLarge),
      headlineMedium: inheriting(geometry.headlineMedium),
      headlineSmall: inheriting(geometry.headlineSmall),
      titleLarge: inheriting(geometry.titleLarge),
      titleMedium: inheriting(geometry.titleMedium),
      titleSmall: inheriting(geometry.titleSmall),
      bodyLarge: inheriting(geometry.bodyLarge),
      bodyMedium: inheriting(geometry.bodyMedium),
      bodySmall: inheriting(geometry.bodySmall),
      labelLarge: inheriting(geometry.labelLarge),
      labelMedium: inheriting(geometry.labelMedium),
      labelSmall: inheriting(geometry.labelSmall),
    );
  }
}
