import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/models/app_settings.dart';

void main() {
  group('AppSettings model', () {
    test('default values start with reminders off, Monday week start, dark theme', () {
      const defaults = AppSettings();
      expect(defaults.globalReminderEnabled, isFalse);
      expect(defaults.globalReminderHour, 20);
      expect(defaults.globalReminderMinute, 0);
      expect(defaults.weekStartDay, DateTime.monday);
      expect(defaults.themeMode, ThemeMode.dark);
    });

    test('toMap and fromMap round-trip values', () {
      const settings = AppSettings(
        globalReminderEnabled: true,
        globalReminderHour: 8,
        globalReminderMinute: 45,
        weekStartDay: DateTime.sunday,
        themeMode: ThemeMode.light,
      );
      expect(AppSettings.fromMap(settings.toMap()), settings);
    });

    test('fromMap sanitizes out-of-range fields', () {
      final restored = AppSettings.fromMap(<String, Object?>{
        'global_reminder_enabled': 1,
        'global_reminder_hour': 30,
        'global_reminder_minute': -5,
        'week_start_day': 99,
        'theme_mode': 'invalid',
      });
      expect(restored.globalReminderEnabled, isTrue);
      expect(restored.globalReminderHour, 23);
      expect(restored.globalReminderMinute, 0);
      expect(restored.weekStartDay, DateTime.monday);
      expect(restored.themeMode, ThemeMode.dark);
    });
  });
}
