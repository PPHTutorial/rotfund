import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App Theme Configuration
/// Light theme: Primary = 0xFF011018 (dark blue), Secondary = 0xFFF8D408 (yellow)
/// Dark theme: Primary = 0xFFF8D408 (yellow), Secondary = 0xFF011018 (dark blue)
class AppTheme {
  // Color Definitions
  static const Color darkBlue = Color(0xFF011018);
  static const Color yellow = Color(0xFFF8CC08);

  // Light Theme Colors
  static const Color lightPrimary = Color(0xFF011018); // Dark blue
  static const Color lightSecondary = Color(0xFFF8CC08); // Yellow
  static const Color lightBackground = Color(
    0xFFF8D408,
  ); // Secondary color (yellow)

  // Dark Theme Colors
  static const Color darkPrimary = Color(0xFFF8CC08); // Yellow
  static const Color darkSecondary = Color(0xFF011018); // Dark blue
  static const Color darkBackground = Color(
    0xFF011018,
  ); // Secondary color (dark blue)

  /// Light Theme
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: lightPrimary,
      brightness: Brightness.light,
      primary: lightPrimary,
      secondary: lightSecondary,
      background: lightSecondary, // Use secondary color as background
    );

    final textTheme = GoogleFonts.redHatDisplayTextTheme();

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: lightSecondary, // Use secondary color
      fontFamily: GoogleFonts.redHatDisplay().fontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: colorScheme.onSurface),
        titleTextStyle: GoogleFonts.redHatDisplay(
          color: colorScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: colorScheme.surface,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.redHatDisplay(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outline.withOpacity(0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.error),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      textTheme: textTheme.copyWith(
        displayLarge: GoogleFonts.redHatDisplay(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: colorScheme.onBackground,
          letterSpacing: -0.5,
        ),
        displayMedium: GoogleFonts.redHatDisplay(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: colorScheme.onBackground,
          letterSpacing: -0.5,
        ),
        displaySmall: GoogleFonts.redHatDisplay(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: colorScheme.onBackground,
        ),
        headlineMedium: GoogleFonts.redHatDisplay(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: colorScheme.onBackground,
        ),
        titleLarge: GoogleFonts.redHatDisplay(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: colorScheme.onBackground,
        ),
        bodyLarge: GoogleFonts.redHatDisplay(
          fontSize: 16,
          color: colorScheme.onBackground,
          height: 1.5,
        ),
        bodyMedium: GoogleFonts.redHatDisplay(
          fontSize: 14,
          color: colorScheme.onBackground,
          height: 1.5,
        ),
        bodySmall: GoogleFonts.redHatDisplay(
          fontSize: 12,
          color: colorScheme.onSurfaceVariant,
          height: 1.4,
        ),
      ),
    );
  }

  /// Dark Theme
  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: darkPrimary,
      brightness: Brightness.dark,
      primary: darkPrimary,
      secondary: darkSecondary,
      background: darkSecondary, // Use secondary color as background
    );

    final textTheme = GoogleFonts.redHatDisplayTextTheme(
      ThemeData.dark().textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: darkSecondary, // Use secondary color
      fontFamily: GoogleFonts.redHatDisplay().fontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: colorScheme.onSurface),
        titleTextStyle: GoogleFonts.redHatDisplay(
          color: colorScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: colorScheme.surface,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.redHatDisplay(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outline.withOpacity(0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.error),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      textTheme: textTheme.copyWith(
        displayLarge: GoogleFonts.redHatDisplay(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: colorScheme.onBackground,
          letterSpacing: -0.5,
        ),
        displayMedium: GoogleFonts.redHatDisplay(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: colorScheme.onBackground,
          letterSpacing: -0.5,
        ),
        displaySmall: GoogleFonts.redHatDisplay(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: colorScheme.onBackground,
        ),
        headlineMedium: GoogleFonts.redHatDisplay(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: colorScheme.onBackground,
        ),
        titleLarge: GoogleFonts.redHatDisplay(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: colorScheme.onBackground,
        ),
        bodyLarge: GoogleFonts.redHatDisplay(
          fontSize: 16,
          color: colorScheme.onBackground,
          height: 1.5,
        ),
        bodyMedium: GoogleFonts.redHatDisplay(
          fontSize: 14,
          color: colorScheme.onBackground,
          height: 1.5,
        ),
        bodySmall: GoogleFonts.redHatDisplay(
          fontSize: 12,
          color: colorScheme.onSurfaceVariant,
          height: 1.4,
        ),
      ),
    );
  }
}
