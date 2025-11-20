// lib/core/theme/app_theme.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// --- CONSOLIDATED APP COLORS (LIGHT) ---
// Merged from your AppColors and my suggestions
class AppColors {
  // Brand
  static const Color primary = Color(0xFF4A90E2);
  static const Color primaryLight = Color(0xFF82B7F5);
  static const Color secondary = Color(0xFF50E3C2);
  static const Color accent = Color(0xFF2C3E50);

  // General UI
  static const Color background = Color(0xFFF4F7FA); // My lighter grey
  static const Color surface = Color(0xFFFFFFFF); // Cards, dialogs
  static const Color divider = Color(0xFFDDDDDD);

  // Text
  static const Color textPrimary = Color(0xFF333333); // My darker grey
  static const Color textSecondary = Color(0xFF7A7A7A); // My lighter grey

  // Status
  static const Color error = Color(0xFFD0021B); // My stronger red
  static const Color success = Color(0xFF2ECC71);
  static const Color warning = Color(0xFFF1C40F);

  // Dashboard Card Colors (from your file)
  static const Color materialsCard = Color(0xFF4A90E2); // Blue
  static const Color quizCard = Color(0xFFFF9500); // Orange
  static const Color progressCard = Color(0xFF2ECC71); // Green
}

// --- CONSOLIDATED APP COLORS (DARK) ---
class AppColorsDark {
  // Brand
  static const Color primary = Color(0xFF5A9CE4); // Lighter blue for dark mode
  static const Color secondary = Color(0xFF50E3C2);
  static const Color accent = Color(0xFF90A4AE); // Lighter accent

  // General UI
  static const Color background = Color(0xFF121212); // True black
  static const Color surface = Color(0xFF1E1E1E); // Dark grey for cards
  static const Color divider = Color(0xFF424242); // Dark divider

  // Text
  static const Color textPrimary = Color(0xFFF5F5F5); // Off-white
  static const Color textSecondary = Color(0xFFB0B0B0); // Grey

  // Status
  static const Color error = Color(0xFFCF6679);
  static const Color success = Color(0xFF81C784);
  static const Color warning = Color(0xFFFFB74D);
}

// --- CONSOLIDATED APP CONSTANTS ---
// Merged from your AppConstants. We will use these in the theme.
class AppConstants {
  // Layout
  static const double screenPadding = 16.0;
  static const double cardPadding = 12.0;

  // Spacing --- ADDED MISSING VALUES ---
  static const double smallSpacing = 8.0;   // Added
  static const double mediumSpacing = 16.0; // Added
  static const double largeSpacing = 24.0;  // Added
  static const double itemSpacing = 12.0;
  // ------------------------------------

  // Radii
  static const double radiusSmall = 8.0;   // Added
  static const double radius = 12.0;
  static const double radiusLarge = 20.0;
  static const double buttonRadius = 12.0; // Added

  // Elevation
  static const double cardElevation = 2.0;
  static const double appBarElevation = 0.0;
  static const double buttonElevation = 2.0; // Added

  // Sizes
  static const double iconSize = 24.0;
  static const double buttonHeight = 48.0;

  // Durations
  static const Duration defaultAnimationDuration = Duration(milliseconds: 240);

  // Logic / Limits (Non-UI)
  static const int maxEmailLength = 254;
  static const int maxPasswordLength = 64;
  static const int maxNameLength = 80;
  static const int maxDescriptionLength = 1000;
  static const String defaultAppTitle = 'Scholar Path';
}

// --- MAIN APP THEME CLASS ---
class AppTheme {
  // --- BASE TEXT THEMES ---
  // Using Poppins for headers (modern, friendly)
  // Using Lato for body text (highly readable)
  static final TextTheme _lightTextTheme = TextTheme(
    displayLarge: GoogleFonts.poppins(
        fontSize: 57, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
    displayMedium: GoogleFonts.poppins(
        fontSize: 45, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
    displaySmall: GoogleFonts.poppins(
        fontSize: 36, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
    headlineLarge: GoogleFonts.poppins(
        fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    headlineMedium: GoogleFonts.poppins(
        fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    headlineSmall: GoogleFonts.poppins(
        fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    titleLarge: GoogleFonts.poppins(
        fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    titleMedium: GoogleFonts.poppins(
        fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    titleSmall: GoogleFonts.poppins(
        fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
    bodyLarge: GoogleFonts.lato(
        fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.textPrimary),
    bodyMedium: GoogleFonts.lato(
        fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textPrimary),
    bodySmall: GoogleFonts.lato(
        fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textSecondary),
    labelLarge: GoogleFonts.lato(
        fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    labelMedium: GoogleFonts.lato(
        fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    labelSmall: GoogleFonts.lato(
        fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
  );

  static final TextTheme _darkTextTheme = TextTheme(
    displayLarge: GoogleFonts.poppins(
        fontSize: 57,
        fontWeight: FontWeight.bold,
        color: AppColorsDark.textPrimary),
    displayMedium: GoogleFonts.poppins(
        fontSize: 45,
        fontWeight: FontWeight.bold,
        color: AppColorsDark.textPrimary),
    displaySmall: GoogleFonts.poppins(
        fontSize: 36,
        fontWeight: FontWeight.bold,
        color: AppColorsDark.textPrimary),
    headlineLarge: GoogleFonts.poppins(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: AppColorsDark.textPrimary),
    headlineMedium: GoogleFonts.poppins(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: AppColorsDark.textPrimary),
    headlineSmall: GoogleFonts.poppins(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppColorsDark.textPrimary),
    titleLarge: GoogleFonts.poppins(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: AppColorsDark.textPrimary),
    titleMedium: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColorsDark.textPrimary),
    titleSmall: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColorsDark.textPrimary),
    bodyLarge: GoogleFonts.lato(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppColorsDark.textPrimary),
    bodyMedium: GoogleFonts.lato(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColorsDark.textPrimary),
    bodySmall: GoogleFonts.lato(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColorsDark.textSecondary),
    labelLarge: GoogleFonts.lato(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColorsDark.textPrimary),
    labelMedium: GoogleFonts.lato(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: AppColorsDark.textPrimary),
    labelSmall: GoogleFonts.lato(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: AppColorsDark.textSecondary),
  );

  // --- LIGHT THEME DATA ---
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.secondary,
      onSecondary: Colors.black,
      error: AppColors.error,
      onError: Colors.white,
      background: AppColors.background,
      onBackground: AppColors.textPrimary,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
    ),
    textTheme: _lightTextTheme,
    scaffoldBackgroundColor: AppColors.background,

    // --- COMPONENT THEMES ---
    appBarTheme: AppBarTheme(
      elevation: AppConstants.appBarElevation,
      backgroundColor: AppColors.primary, // Back to your original blue
      titleTextStyle: _lightTextTheme.titleLarge?.copyWith(color: Colors.white),
      iconTheme: const IconThemeData(color: Colors.white),
    ),

    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surface,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textSecondary,
      selectedIconTheme: IconThemeData(color: AppColors.primary),
      unselectedIconTheme: IconThemeData(color: AppColors.textSecondary),
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
    ),

    tabBarTheme: const TabBarThemeData(
      labelColor: Colors.white,
      unselectedLabelColor: Color(0xCCFFFFFF),
      indicatorColor: Colors.white,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        textStyle: _lightTextTheme.labelLarge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radius),
        ),
        minimumSize: const Size.fromHeight(AppConstants.buttonHeight),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface, // Use surface color
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.radius),
        borderSide: BorderSide.none, // Cleaner look
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.radius),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.radius),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      labelStyle: _lightTextTheme.bodyMedium,
      hintStyle: _lightTextTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),

    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
      ),
      margin: const EdgeInsets.all(AppConstants.itemSpacing / 2),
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

  // --- DARK THEME DATA ---
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: AppColorsDark.primary,
      onPrimary: Colors.black,
      secondary: AppColorsDark.secondary,
      onSecondary: Colors.black,
      error: AppColorsDark.error,
      onError: Colors.black,
      background: AppColorsDark.background,
      onBackground: AppColorsDark.textPrimary,
      surface: AppColorsDark.surface,
      onSurface: AppColorsDark.textPrimary,
    ),
    textTheme: _darkTextTheme,
    scaffoldBackgroundColor: AppColorsDark.background,

    // --- COMPONENT THEMES (DARK) ---
    appBarTheme: AppBarTheme(
      elevation: AppConstants.appBarElevation,
      backgroundColor: AppColorsDark.surface, // Dark surface, not blue
      titleTextStyle: _darkTextTheme.titleLarge, // Uses dark theme's primary text
      iconTheme: const IconThemeData(color: AppColorsDark.primary),
    ),

    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColorsDark.surface,
      selectedItemColor: AppColorsDark.primary,
      unselectedItemColor: AppColorsDark.textSecondary,
      selectedIconTheme: IconThemeData(color: AppColorsDark.primary),
      unselectedIconTheme: IconThemeData(color: AppColorsDark.textSecondary),
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
    ),

    tabBarTheme: const TabBarThemeData(
      labelColor: AppColorsDark.primary,
      unselectedLabelColor: AppColorsDark.textSecondary,
      indicatorColor: AppColorsDark.primary,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColorsDark.primary,
        foregroundColor: Colors.black, // Dark text on light blue
        textStyle: _darkTextTheme.labelLarge?.copyWith(color: Colors.black),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radius),
        ),
        minimumSize: const Size.fromHeight(AppConstants.buttonHeight),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColorsDark.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.radius),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.radius),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.radius),
        borderSide: const BorderSide(color: AppColorsDark.primary, width: 2),
      ),
      labelStyle: _darkTextTheme.bodyMedium,
      hintStyle: _darkTextTheme.bodyMedium?.copyWith(color: AppColorsDark.textSecondary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),

    cardTheme: CardThemeData(
      color: AppColorsDark.surface,
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
      ),
      margin: const EdgeInsets.all(AppConstants.itemSpacing / 2),
    ),

    iconTheme: const IconThemeData(
      color: AppColorsDark.primary,
      size: AppConstants.iconSize,
    ),

    dividerTheme: const DividerThemeData(
      color: AppColorsDark.divider,
      thickness: 1,
    ),
  );
}