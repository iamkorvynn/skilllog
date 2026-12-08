import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/core/theme/app_colors.dart';
import 'package:skilllog/core/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    test('dark theme uses Material 3 with amber primary and teal secondary', () {
      final theme = AppTheme.dark();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.dark);
      expect(theme.colorScheme.primary, AppColors.amber);
      expect(theme.colorScheme.secondary, AppColors.teal);
      expect(theme.scaffoldBackgroundColor, AppColors.darkBackground);
    });

    test('light theme uses Material 3 with light surface', () {
      final theme = AppTheme.light();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
      expect(theme.colorScheme.primary, AppColors.amberDeep);
      expect(theme.colorScheme.secondary, AppColors.tealDeep);
      expect(theme.scaffoldBackgroundColor, AppColors.lightBackground);
    });

    test('dark theme configures card, input, and navigation bar themes', () {
      final theme = AppTheme.dark();
      expect(theme.cardTheme.shape, isA<RoundedRectangleBorder>());
      expect(theme.inputDecorationTheme.filled, isTrue);
      expect(theme.navigationBarTheme.backgroundColor, AppColors.darkSurface);
      expect(theme.appBarTheme.centerTitle, isFalse);
    });

    test('light theme configures card, input, and navigation bar themes', () {
      final theme = AppTheme.light();
      expect(theme.cardTheme.shape, isA<RoundedRectangleBorder>());
      expect(theme.inputDecorationTheme.filled, isTrue);
      expect(theme.navigationBarTheme.backgroundColor, AppColors.lightSurface);
      expect(theme.dividerTheme.color, isNull);
      expect(theme.colorScheme.outline, AppColors.lightOutline);
    });
  });
}
