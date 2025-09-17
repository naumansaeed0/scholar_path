// lib/core/app_theme.dart
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_fonts.dart';
import 'app_constants.dart';

final ThemeData appTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  scaffoldBackgroundColor: AppColors.background,
  primaryColor: AppColors.primary,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    surface: AppColors.surface,
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    onSurface: AppColors.textPrimary,
  ),
  appBarTheme: AppBarTheme(
    elevation: AppConstants.appBarElevation,
    backgroundColor: AppColors.primary,
    titleTextStyle: AppFonts.titleLarge.copyWith(color: Colors.white),
    iconTheme: const IconThemeData(color: Colors.white),
  ),
  textTheme: const TextTheme(
    displayLarge: AppFonts.displayLarge,
    displayMedium: AppFonts.displayMedium,
    headlineLarge: AppFonts.headlineLarge,
    titleLarge: AppFonts.titleLarge,
    bodyLarge: AppFonts.bodyLarge,
    bodyMedium: AppFonts.bodyMedium,
    labelLarge: AppFonts.labelLarge,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      textStyle: AppFonts.labelLarge,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radius),
      ),
      minimumSize: const Size.fromHeight(AppConstants.buttonHeight),
      elevation: AppConstants.buttonElevation,
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.surface,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppConstants.radius),
      borderSide: BorderSide(
        color: AppColors.primary.withValues(alpha: 0.4), // ✅ fixed
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppConstants.radius),
      borderSide: const BorderSide(color: AppColors.primary),
    ),
    labelStyle: AppFonts.bodyMedium,
    hintStyle: AppFonts.bodyMedium.copyWith(color: AppColors.textSecondary),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  ),
  cardTheme: CardThemeData( // ✅ fixed
    color: AppColors.surface,
    elevation: AppConstants.cardElevation,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
    ),
    margin: const EdgeInsets.all(8),
  ),
  iconTheme: const IconThemeData(
    color: AppColors.primary,
    size: AppConstants.iconSize,
  ),
  dividerTheme: const DividerThemeData(
    color: AppColors.divider,
    thickness: 1,
  ),
);
