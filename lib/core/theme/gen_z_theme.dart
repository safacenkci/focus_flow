import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class GenZTheme {
  static const Color bg = Color(0xFF121214);
  static const Color acidGreen = Color(0xFFC1FF00);
  static const Color hotPink = Color(0xFFFF2E63);
  static const Color electricPurple = Color(0xFF9D00FF);
  static const Color sunnyYellow = Color(0xFFFFD600);
  static const Color inkBlack = Color(0xFF000000);
  static const Color paperWhite = Color(0xFFF4F4F4);

  static List<BoxShadow> get hardShadow => [
        const BoxShadow(
          color: inkBlack,
          offset: Offset(6, 6),
          blurRadius: 0,
          spreadRadius: 0,
        ),
      ];

  static TextStyle get bungeeFont => GoogleFonts.bungee();
  static TextStyle get spaceGroteskFont => GoogleFonts.spaceGrotesk();
  static TextStyle get vt323Font => GoogleFonts.vt323();
  static TextStyle get permanentMarkerFont => GoogleFonts.permanentMarker();

  static ThemeData get themeData => ThemeData(
        scaffoldBackgroundColor: bg,
        primaryColor: acidGreen,
        useMaterial3: true,
        fontFamily: GoogleFonts.spaceGrotesk().fontFamily,
        colorScheme: const ColorScheme.dark(
          primary: acidGreen,
          secondary: hotPink,
          surface: bg,
          background: bg,
          onPrimary: inkBlack,
          onSecondary: paperWhite,
          onSurface: paperWhite,
          onBackground: paperWhite,
        ),
      );
}
