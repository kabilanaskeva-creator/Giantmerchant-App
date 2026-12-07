import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';

/// Ant Design-inspired theme tailored to the Giant Merchants Forest Green, Gold & Cream brand.
class AppTheme {
  AppTheme._();

  static const String defaultFontFamily = 'AppSans';
  static const List<String> defaultFontFallback = [
    'Roboto',
    'Arial',
    'sans-serif',
  ];

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme.light(
      primary: AppColors.brandForestGreen,
      onPrimary: Colors.white,
      secondary: AppColors.brandGold,
      onSecondary: AppColors.brandDarkForestGreen,
      surface: AppColors.colorBgContainer,
      onSurface: AppColors.colorText,
      error: AppColors.colorError,
      onError: Colors.white,
      outline: AppColors.colorBorder,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: defaultFontFamily,
      fontFamilyFallback: defaultFontFallback,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.colorBgLayout,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.brandForestGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: AppColors.brandForestGreen,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        titleTextStyle: TextStyle(
          fontFamily: defaultFontFamily,
          fontFamilyFallback: defaultFontFallback,
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.colorBgContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: const BorderSide(color: AppColors.colorBorderSecondary),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.colorSplit,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.colorBgContainer,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 11,
        ),
        hintStyle: const TextStyle(
          fontFamily: defaultFontFamily,
          fontFamilyFallback: defaultFontFallback,
          color: AppColors.colorTextQuaternary,
          fontSize: 14,
        ),
        labelStyle: const TextStyle(
          fontFamily: defaultFontFamily,
          fontFamilyFallback: defaultFontFallback,
          color: AppColors.colorTextSecondary,
          fontSize: 13.5,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          borderSide: const BorderSide(color: AppColors.colorBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          borderSide: const BorderSide(color: AppColors.colorBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          borderSide: const BorderSide(
            color: AppColors.brandGold,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          borderSide: const BorderSide(color: AppColors.colorError),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: AppColors.colorBgContainer,
        headerBackgroundColor: AppColors.brandForestGreen,
        headerForegroundColor: AppColors.brandGoldLight,
        rangeSelectionBackgroundColor: AppColors.brandGoldSurface,
        todayBorder: const BorderSide(color: AppColors.brandGold),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.brandDarkForestGreen,
        contentTextStyle: const TextStyle(
          fontFamily: defaultFontFamily,
          fontFamilyFallback: defaultFontFallback,
          color: Colors.white,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
      ),
    );
  }
}
