import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTypography {
  AppTypography._();

  static TextTheme buildTextTheme(TextTheme base, String languageCode) {
    if (languageCode == 'ar') {
      final cairo = GoogleFonts.cairoTextTheme(base);
      return cairo.copyWith(
        bodyLarge: cairo.bodyLarge?.copyWith(height: 1.35),
        bodyMedium: cairo.bodyMedium?.copyWith(height: 1.35),
        bodySmall: cairo.bodySmall?.copyWith(height: 1.35),
        titleMedium: cairo.titleMedium?.copyWith(height: 1.35, fontWeight: FontWeight.w700),
        titleLarge: cairo.titleLarge?.copyWith(height: 1.35, fontWeight: FontWeight.w700),
        headlineSmall: cairo.headlineSmall?.copyWith(height: 1.35, fontWeight: FontWeight.w800),
      );
    }
    final inter = GoogleFonts.interTextTheme(base);
    return inter.copyWith(
      titleMedium: inter.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      titleLarge: inter.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      headlineSmall: inter.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
    );
  }
}
