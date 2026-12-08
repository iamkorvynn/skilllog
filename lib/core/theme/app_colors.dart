import 'package:material_ui/material_ui.dart';

/// Brand and surface color tokens for SkillLog's practice-room palette.
class AppColors {
  const AppColors._();

  // Primary & secondary accents
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberBright = Color(0xFFFBBF24);
  static const Color amberDeep = Color(0xFFD97706);

  static const Color teal = Color(0xFF14B8A6);
  static const Color tealBright = Color(0xFF2DD4BF);
  static const Color tealDeep = Color(0xFF0D9488);

  // Dark surfaces (deep practice-room slate)
  static const Color darkBackground = Color(0xFF0E1116);
  static const Color darkSurface = Color(0xFF161B22);
  static const Color darkSurfaceHigh = Color(0xFF1E2530);
  static const Color darkOutline = Color(0xFF2C3544);
  static const Color darkTextPrimary = Color(0xFFF3F4F6);
  static const Color darkTextSecondary = Color(0xFF9CA3AF);

  // Light surfaces (warm studio paper)
  static const Color lightBackground = Color(0xFFF7F5F0);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceHigh = Color(0xFFECE8DF);
  static const Color lightOutline = Color(0xFFD6D0C4);
  static const Color lightTextPrimary = Color(0xFF18181B);
  static const Color lightTextSecondary = Color(0xFF52525B);

  // Semantic colors
  static const Color streakFlame = Color(0xFFF97316);
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFEAB308);
  static const Color danger = Color(0xFFEF4444);

  /// Curated skill accent colors available when creating or editing a skill.
  static const List<Color> skillPalette = <Color>[
    Color(0xFFF59E0B), // Practice Amber
    Color(0xFF14B8A6), // Studio Teal
    Color(0xFFF97316), // Ember Orange
    Color(0xFFEC4899), // Rose Pink
    Color(0xFF8B5CF6), // Violet
    Color(0xFF22C55E), // Emerald
    Color(0xFF06B6D4), // Cyan
    Color(0xFFEF4444), // Crimson
    Color(0xFFEAB308), // Gold
    Color(0xFF6366F1), // Indigo
  ];

  /// Returns a high-contrast foreground color for text/icons on [background].
  static Color contrastOn(Color background) {
    return background.computeLuminance() > 0.45
        ? const Color(0xFF111827)
        : Colors.white;
  }
}
