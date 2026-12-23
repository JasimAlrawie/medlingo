import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary seed (Medical Teal)
  static const Color primaryTeal = Color(0xFF0F766E);
  static const Color primaryTealDark = Color(0xFF115E59);

  // Gamification semantics
  static const Color streakFlame = Color(0xFFEA580C);
  static const Color xpGold = Color(0xFFF59E0B);
  static const Color gemSky = Color(0xFF0284C7);
  static const Color correctEmerald = Color(0xFF16A34A);
  static const Color wrongCrimson = Color(0xFFDC2626);
  static const Color almostAmber = Color(0xFFD97706);

  // Root chip colors
  static const Color prefixIndigo = Color(0xFF4F46E5);
  static const Color rootTeal = Color(0xFF0F766E);
  static const Color suffixAmber = Color(0xFFD97706);
  static const Color combiningViolet = Color(0xFF7C3AED);

  // Surfaces
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color darkBackground = Color(0xFF0B1220);
  static const Color darkCard = Color(0xFF131C2E);

  static Color fromHex(String hex) {
    final cleaned = hex.replaceAll('#', '');
    final value = int.tryParse(cleaned, radix: 16) ?? 0x0F766E;
    return Color(0xFF000000 | value);
  }

  static Color rootTypeColor(String type) {
    switch (type) {
      case 'prefix':
        return prefixIndigo;
      case 'root':
        return rootTeal;
      case 'suffix':
        return suffixAmber;
      case 'combining_form':
        return combiningViolet;
      default:
        return rootTeal;
    }
  }
}
