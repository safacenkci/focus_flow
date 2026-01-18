import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Minimalist Student-Friendly Theme for FocusFlow
/// Matte Dark Background with Soft Pastel accents
class AppTheme {
  // Color Palette - Matte Dark (Easy on the eyes)
  static const Color backgroundDark = Color(0xFF1E1E24); // Soft deep charcoal
  static const Color backgroundDarker = Color(0xFF16161A);
  static const Color surface = Color(0xFF2A2A32);
  static const Color surfaceLight = Color(0xFF3A3A42);

  // Accent Colors - Soft Pastels (Not harsh neons)
  static const Color softMint = Color(0xFF7FDBCA); // Soft Mint for Work
  static const Color softCoral = Color(0xFFFF9A8B); // Soft Coral for Break
  static const Color accentBlue = Color(0xFF6B9BD1);

  // Legacy support (keeping for compatibility)
  static const Color neonMint = softMint;
  static const Color electricPurple = softCoral;

  // Text Colors - High legibility but not blinding
  static const Color textPrimary = Color(0xFFEAEAEA); // Soft white
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color textTertiary = Color(0xFF808080);

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // Work/Break Colors - Soft Pastels
  static const Color workColor = softMint;
  static const Color breakColor = softCoral;

  // Glow Effects - Subtle (not harsh)
  static List<BoxShadow> get neonMintGlow => [
        BoxShadow(
          color: softMint.withValues(alpha: 0.3),
          blurRadius: 15,
          spreadRadius: 1,
        ),
        BoxShadow(
          color: softMint.withValues(alpha: 0.2),
          blurRadius: 30,
          spreadRadius: 2,
        ),
      ];

  static List<BoxShadow> get electricPurpleGlow => [
        BoxShadow(
          color: softCoral.withValues(alpha: 0.3),
          blurRadius: 15,
          spreadRadius: 1,
        ),
        BoxShadow(
          color: softCoral.withValues(alpha: 0.2),
          blurRadius: 30,
          spreadRadius: 2,
        ),
      ];

  // Legacy support
  static List<BoxShadow> get softMintGlow => neonMintGlow;
  static List<BoxShadow> get softCoralGlow => electricPurpleGlow;

  // Typography
  static TextTheme get textTheme => TextTheme(
        displayLarge: GoogleFonts.poppins(
          fontSize: 64,
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: -1,
        ),
        displayMedium: GoogleFonts.poppins(
          fontSize: 48,
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: -0.5,
        ),
        displaySmall: GoogleFonts.poppins(
          fontSize: 36,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        headlineLarge: GoogleFonts.poppins(
          fontSize: 32,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        headlineMedium: GoogleFonts.poppins(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        headlineSmall: GoogleFonts.poppins(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        titleLarge: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        titleMedium: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: textPrimary,
        ),
        titleSmall: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: textPrimary,
        ),
        bodyLarge: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.normal,
          color: textPrimary,
        ),
        bodyMedium: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.normal,
          color: textSecondary,
        ),
        bodySmall: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.normal,
          color: textTertiary,
        ),
        labelLarge: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: textPrimary,
          letterSpacing: 1.5,
        ),
        labelMedium: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: textSecondary,
          letterSpacing: 1.2,
        ),
        labelSmall: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: textTertiary,
          letterSpacing: 1,
        ),
      );

  // Dark Theme
  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: backgroundDark,
        colorScheme: const ColorScheme.dark(
          primary: neonMint,
          secondary: electricPurple,
          surface: surface,
          error: error,
          onPrimary: backgroundDark,
          onSecondary: textPrimary,
          onSurface: textPrimary,
          onError: textPrimary,
        ),
        textTheme: textTheme,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          iconTheme: const IconThemeData(color: textPrimary),
        ),
        cardTheme: CardThemeData(
          color: surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: neonMint,
            foregroundColor: backgroundDark,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: textSecondary,
            textStyle: textTheme.labelMedium,
          ),
        ),
        iconTheme: const IconThemeData(
          color: textPrimary,
          size: 24,
        ),
      );

  // Light Theme
  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF0F0F3),
        colorScheme: const ColorScheme.light(
          primary: softMint,
          secondary: softCoral,
          surface: Color(0xFFFFFFFF),
          error: error,
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: Color(0xFF2A2A32),
          onError: Colors.white,
        ),
        textTheme: textTheme.apply(
          bodyColor: const Color(0xFF2A2A32),
          displayColor: const Color(0xFF2A2A32),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: const Color(0xFF2A2A32),
          ),
          iconTheme: const IconThemeData(color: Color(0xFF2A2A32)),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFFFFFFFF),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: softMint,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: textSecondary,
            textStyle: textTheme.labelMedium,
          ),
        ),
        iconTheme: const IconThemeData(
          color: Color(0xFF2A2A32),
          size: 24,
        ),
      );

  static LinearGradient get backgroundGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          backgroundDark,
          backgroundDarker,
          backgroundDark,
        ],
        stops: [0.0, 0.5, 1.0],
      );

  static LinearGradient get neonMintGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          softMint,
          softMint.withValues(alpha: 0.8),
        ],
      );

  static LinearGradient get electricPurpleGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          softCoral,
          softCoral.withValues(alpha: 0.8),
        ],
      );

  // Soft gradients
  static LinearGradient get softMintGradient => neonMintGradient;
  static LinearGradient get softCoralGradient => electricPurpleGradient;

  // Glassmorphism Helper
  static BoxDecoration get glassmorphismDecoration => BoxDecoration(
        color: surface.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: textPrimary.withValues(alpha: 0.1),
          width: 1,
        ),
      );
}
