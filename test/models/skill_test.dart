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
  });
}
