import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TingTingTheme {
  // Theme Colors
  static const Color primary = Color(0xFF944A00);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFF28C38);
  static const Color onPrimaryContainer = Color(0xFF602E00);
  
  static const Color secondary = Color(0xFF006A65);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFF9CF2EA);
  static const Color onSecondaryContainer = Color(0xFF02716B);

  static const Color tertiary = Color(0xFF735C00);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFC7A21B);
  static const Color onTertiaryContainer = Color(0xFF4A3A00);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  static const Color background = Color(0xFFFAF9F8);
  static const Color onBackground = Color(0xFF1A1C1C);
  static const Color surface = Color(0xFFFAF9F8);
  static const Color onSurface = Color(0xFF1A1C1C);
  static const Color surfaceVariant = Color(0xFFE3E2E1);
  static const Color onSurfaceVariant = Color(0xFF554337);
  static const Color outline = Color(0xFF887365);
  static const Color outlineVariant = Color(0xFFDBC2B2);
  
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF4F3F2);
  static const Color surfaceContainer = Color(0xFFEEEEED);
  static const Color surfaceContainerHigh = Color(0xFFE9E8E7);
  static const Color surfaceContainerHighest = Color(0xFFE3E2E1);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: primary,
        onPrimary: onPrimary,
        primaryContainer: primaryContainer,
        onPrimaryContainer: onPrimaryContainer,
        secondary: secondary,
        onSecondary: onSecondary,
        secondaryContainer: secondaryContainer,
        onSecondaryContainer: onSecondaryContainer,
        tertiary: tertiary,
        onTertiary: onTertiary,
        tertiaryContainer: tertiaryContainer,
        onTertiaryContainer: onTertiaryContainer,
        error: error,
        onError: onError,
        errorContainer: errorContainer,
        onErrorContainer: onErrorContainer,
        surface: surface,
        onSurface: onSurface,
        surfaceContainerHighest: surfaceVariant,
        onSurfaceVariant: onSurfaceVariant,
        outline: outline,
        outlineVariant: outlineVariant,
      ),
      scaffoldBackgroundColor: background,
      textTheme: TextTheme(
        displayLarge: GoogleFonts.manrope(
          fontWeight: FontWeight.w800,
          color: primary,
          letterSpacing: -1.5,
        ),
        displayMedium: GoogleFonts.manrope(
          fontWeight: FontWeight.w800,
          color: primary,
        ),
        displaySmall: GoogleFonts.manrope(
          fontWeight: FontWeight.w700,
          color: primary,
        ),
        headlineLarge: GoogleFonts.manrope(fontWeight: FontWeight.w700),
        headlineMedium: GoogleFonts.manrope(fontWeight: FontWeight.w600),
        headlineSmall: GoogleFonts.manrope(fontWeight: FontWeight.w600),
        titleLarge: GoogleFonts.publicSans(fontWeight: FontWeight.w600),
        titleMedium: GoogleFonts.publicSans(fontWeight: FontWeight.w500),
        titleSmall: GoogleFonts.publicSans(fontWeight: FontWeight.w500),
        bodyLarge: GoogleFonts.publicSans(fontWeight: FontWeight.w400),
        bodyMedium: GoogleFonts.publicSans(fontWeight: FontWeight.w400),
        bodySmall: GoogleFonts.publicSans(fontWeight: FontWeight.w400),
        labelLarge: GoogleFonts.publicSans(fontWeight: FontWeight.w500),
        labelMedium: GoogleFonts.publicSans(fontWeight: FontWeight.w500),
        labelSmall: GoogleFonts.publicSans(fontWeight: FontWeight.w500),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: surfaceContainerLowest,
          foregroundColor: onSurface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: outlineVariant, width: 1.0),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      // No-Line enforcement: Cards typically have soft shadows or varied container colors rather than borders
      cardTheme: CardThemeData(
        color: surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    );
  }
}
