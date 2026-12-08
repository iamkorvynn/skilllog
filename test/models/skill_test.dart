import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/models/skill.dart';

void main() {
  group('Skill model', () {
    const sample = Skill(
      id: 1,
      name: 'Guitar',
      category: 'Music',
      colorValue: 0xFFF59E0B,
      iconKey: 'music_note',
      dailyTargetMinutes: 30,
      weeklyTargetMinutes: 180,
      notes: 'Chord transitions and scales',
      isFocus: true,
      reminderEnabled: true,
      reminderHour: 19,
      reminderMinute: 30,
      createdAtMs: 1700000000000,
      updatedAtMs: 1700000005000,
    );

    test('toMap and fromMap preserve all fields', () {
      final map = sample.toMap();
      final restored = Skill.fromMap(map);
      expect(restored, sample);
      expect(restored.color, const Color(0xFFF59E0B));
      expect(restored.hasCustomReminderTime, isTrue);
    });

    test('toMap omits null id for SQLite autoincrement insert', () {
      final unsaved = sample.copyWith();
      final newSkill = Skill(
        name: unsaved.name,
        category: unsaved.category,
        colorValue: unsaved.colorValue,
        iconKey: unsaved.iconKey,
        dailyTargetMinutes: unsaved.dailyTargetMinutes,
        weeklyTargetMinutes: unsaved.weeklyTargetMinutes,
        createdAtMs: unsaved.createdAtMs,
        updatedAtMs: unsaved.updatedAtMs,
      );
      expect(newSkill.toMap().containsKey('id'), isFalse);
      expect(newSkill.hasCustomReminderTime, isFalse);
    });

    test('copyWith updates specified fields and clearReminderTime clears time', () {
      final updated = sample.copyWith(
        name: 'Electric Guitar',
        isFocus: false,
        clearReminderTime: true,
      );
      expect(updated.name, 'Electric Guitar');
      expect(updated.isFocus, isFalse);
      expect(updated.reminderHour, isNull);
      expect(updated.reminderMinute, isNull);
      expect(updated.hasCustomReminderTime, isFalse);
      expect(updated.dailyTargetMinutes, 30);
    });

    test('equality and hashCode match identical values and differ on change', () {
      final copy = sample.copyWith();
      expect(copy, sample);
      expect(copy.hashCode, sample.hashCode);
      expect(sample.copyWith(name: 'Bass'), isNot(sample));
    });

    test('hasCustomReminderTime requires both hour and minute', () {
      final onlyHour = Skill(
        name: 'Piano',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'piano',
        dailyTargetMinutes: 20,
        weeklyTargetMinutes: 100,
        reminderHour: 19,
        createdAtMs: 1,
        updatedAtMs: 1,
      );
      expect(onlyHour.hasCustomReminderTime, isFalse);
    });

    test('fromMap applies defaults when optional columns are null', () {
      final restored = Skill.fromMap(<String, Object?>{
        'id': 5,
        'name': 'Drawing',
        'category': 'Design',
        'color_value': 0xFF14B8A6,
        'icon_key': 'brush',
        'daily_target_minutes': 15,
        'weekly_target_minutes': 90,
        'notes': null,
        'is_focus': null,
        'reminder_enabled': null,
        'reminder_hour': null,
        'reminder_minute': null,
        'created_at_ms': 100,
        'updated_at_ms': 200,
      });
      expect(restored.notes, '');
      expect(restored.isFocus, isFalse);
      expect(restored.reminderEnabled, isFalse);
    });

    test('assertions reject negative daily or weekly target minutes', () {
      expect(
        () => Skill(
          name: 'Bad',
          category: 'Other',
          colorValue: 0xFFF59E0B,
          iconKey: 'star',
          dailyTargetMinutes: -1,
          weeklyTargetMinutes: 0,
          createdAtMs: 1,
          updatedAtMs: 1,
        ),
        throwsAssertionError,
      );
      expect(
        () => Skill(
          name: 'Bad',
          category: 'Other',
          colorValue: 0xFFF59E0B,
          iconKey: 'star',
          dailyTargetMinutes: 0,
          weeklyTargetMinutes: -5,
          createdAtMs: 1,
          updatedAtMs: 1,
        ),
        throwsAssertionError,
      );
    });
  });
}
