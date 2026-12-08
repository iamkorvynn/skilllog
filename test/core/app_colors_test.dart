import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/core/theme/app_colors.dart';

void main() {
  group('AppColors', () {
    test('skillPalette contains 10 unique colors', () {
      expect(AppColors.skillPalette.length, 10);
      expect(AppColors.skillPalette.toSet().length, 10);
    });

    test('contrastOn returns dark text on bright amber', () {
      expect(AppColors.contrastOn(AppColors.amberBright), const Color(0xFF111827));
    });

    test('contrastOn returns white on dark surface', () {
      expect(AppColors.contrastOn(AppColors.darkBackground), Colors.white);
    });

    test('contrastOn returns high-contrast foreground for every palette swatch', () {
      for (final color in AppColors.skillPalette) {
        final fg = AppColors.contrastOn(color);
        expect(
          fg == Colors.white || fg == const Color(0xFF111827),
          isTrue,
        );
      }
    });

    test('brand accents and semantic tokens are distinct non-transparent colors', () {
      expect(AppColors.amber.a, 1.0);
      expect(AppColors.teal.a, 1.0);
      expect(AppColors.amber, isNot(AppColors.teal));
      expect(AppColors.darkSurface, isNot(AppColors.lightSurface));
    });
  });
}
