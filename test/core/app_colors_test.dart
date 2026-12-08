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
  });
}
