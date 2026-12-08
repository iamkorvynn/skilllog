import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/models/app_settings.dart';
import 'package:skilllog/models/practice_session.dart';
import 'package:skilllog/models/session_filter.dart';
import 'package:skilllog/models/skill.dart';
import 'package:skilllog/models/stats_models.dart';

void main() {
  group('Domain models edge cases', () {
    const baseSkill = Skill(
      id: 7,
      name: 'Violin',
      category: 'Music',
      colorValue: 0xFF8B5CF6,
      iconKey: 'music_note',
      dailyTargetMinutes: 30,
      weeklyTargetMinutes: 180,
      notes: 'Bow control',
      isFocus: false,
      reminderEnabled: true,
      reminderHour: 18,
      reminderMinute: 15,
      createdAtMs: 1000,
      updatedAtMs: 2000,
    );

    test('Skill copyWith updates every individual field cleanly', () {
      final updated = baseSkill.copyWith(
        id: 8,
        name: 'Cello',
        category: 'Classical',
        colorValue: 0xFF14B8A6,
        iconKey: 'piano',
        dailyTargetMinutes: 45,
        weeklyTargetMinutes: 270,
        notes: 'Vibrato',
        isFocus: true,
        reminderEnabled: false,
        reminderHour: 21,
        reminderMinute: 45,
        createdAtMs: 3000,
        updatedAtMs: 4000,
      );
      expect(updated.id, 8);
      expect(updated.name, 'Cello');
      expect(updated.category, 'Classical');
      expect(updated.colorValue, 0xFF14B8A6);
      expect(updated.iconKey, 'piano');
      expect(updated.dailyTargetMinutes, 45);
      expect(updated.weeklyTargetMinutes, 270);
      expect(updated.notes, 'Vibrato');
      expect(updated.isFocus, isTrue);
      expect(updated.reminderEnabled, isFalse);
      expect(updated.reminderHour, 21);
      expect(updated.reminderMinute, 45);
      expect(updated.createdAtMs, 3000);
      expect(updated.updatedAtMs, 4000);
    });

    test('Skill hasCustomReminderTime is false when only minute is set', () {
      final s = baseSkill.copyWith(clearReminderTime: true).copyWith(reminderMinute: 30);
      expect(s.hasCustomReminderTime, isFalse);
    });

    test('Skill toMap encodes booleans as 0/1 integers', () {
      final off = baseSkill.copyWith(isFocus: false, reminderEnabled: false).toMap();
      expect(off['is_focus'], 0);
      expect(off['reminder_enabled'], 0);
      final on = baseSkill.copyWith(isFocus: true, reminderEnabled: true).toMap();
      expect(on['is_focus'], 1);
      expect(on['reminder_enabled'], 1);
    });

    test('Skill inequality detects difference in targets or notes', () {
      expect(baseSkill.copyWith(notes: 'Other'), isNot(baseSkill));
      expect(baseSkill.copyWith(dailyTargetMinutes: 10), isNot(baseSkill));
      expect(baseSkill.copyWith(weeklyTargetMinutes: 10), isNot(baseSkill));
    });

    test('PracticeSession copyWith preserves unchanged fields and swaps id/skillId', () {
      const s = PracticeSession(
        id: 1,
        skillId: 2,
        practicedAtMs: 5000,
        durationMinutes: 25,
        notes: 'Run',
        rating: 4,
        source: SessionSource.manual,
        createdAtMs: 6000,
      );
      final updated = s.copyWith(
        id: 9,
        skillId: 3,
        practicedAtMs: 7000,
        source: SessionSource.timer,
        createdAtMs: 8000,
      );
      expect(updated.id, 9);
      expect(updated.skillId, 3);
      expect(updated.practicedAtMs, 7000);
      expect(updated.durationMinutes, 25);
      expect(updated.notes, 'Run');
      expect(updated.rating, 4);
      expect(updated.source, SessionSource.timer);
      expect(updated.createdAtMs, 8000);
    });

    test('PracticeSession asserts negative duration throws', () {
      expect(
        () => PracticeSession(
          skillId: 1,
          practicedAtMs: 1000,
          durationMinutes: -5,
          rating: 3,
          createdAtMs: 1000,
        ),
        throwsAssertionError,
      );
    });

    test('SessionSource storageValue matches expected strings', () {
      expect(SessionSource.manual.storageValue, 'manual');
      expect(SessionSource.timer.storageValue, 'timer');
    });

    test('SessionFilter copyWith updates each field independently', () {
      const f = SessionFilter();
      final f1 = f.copyWith(query: 'arpeggio');
      expect(f1.query, 'arpeggio');
      expect(f1.skillId, isNull);
      final f2 = f1.copyWith(skillId: 4);
      expect(f2.skillId, 4);
      final f3 = f2.copyWith(dateRange: DateRangeFilter.thisMonth);
      expect(f3.dateRange, DateRangeFilter.thisMonth);
      expect(f3.query, 'arpeggio');
      expect(f3.skillId, 4);
    });

    test('AppSettings toMap stores id=1 and ThemeMode name', () {
      const s = AppSettings(
        globalReminderEnabled: true,
        globalReminderHour: 7,
        globalReminderMinute: 30,
        weekStartDay: DateTime.saturday,
        themeMode: ThemeMode.system,
      );
      final map = s.toMap();
      expect(map['id'], 1);
      expect(map['global_reminder_enabled'], 1);
      expect(map['theme_mode'], 'system');
    });

    test('AppSettings fromMap clamps negative hour and >59 minute', () {
      final restored = AppSettings.fromMap(<String, Object?>{
        'global_reminder_hour': -10,
        'global_reminder_minute': 75,
        'week_start_day': 0,
      });
      expect(restored.globalReminderHour, 0);
      expect(restored.globalReminderMinute, 59);
      expect(restored.weekStartDay, DateTime.monday);
    });

    test('SkillStats dailyProgress and weeklyProgress return exact fractions', () {
      const stats = SkillStats(
        skillId: 1,
        totalMinutes: 100,
        sessionCount: 2,
        averageMinutes: 50,
        currentStreak: 2,
        bestStreak: 2,
        minutesToday: 15,
        minutesThisWeek: 60,
        dailyTargetMinutes: 60,
        weeklyTargetMinutes: 240,
        practicedToday: true,
      );
      expect(stats.dailyProgress, closeTo(0.25, 0.0001));
      expect(stats.weeklyProgress, closeTo(0.25, 0.0001));
    });

    test('SkillStats dailyTargetMet is true on exact boundary', () {
      const stats = SkillStats(
        skillId: 1,
        totalMinutes: 30,
        sessionCount: 1,
        averageMinutes: 30,
        currentStreak: 1,
        bestStreak: 1,
        minutesToday: 30,
        minutesThisWeek: 150,
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
        practicedToday: true,
      );
      expect(stats.dailyTargetMet, isTrue);
      expect(stats.weeklyTargetMet, isTrue);
    });

    test('DailyTotal, WeeklyTotal, and SkillMinuteBreakdown store fields accurately', () {
      final day = DailyTotal(dayLocal: DateTime(2026, 12, 8), totalMinutes: 90, sessionCount: 3);
      final week = WeeklyTotal(weekStartLocal: DateTime(2026, 12, 7), totalMinutes: 200, sessionCount: 6);
      const breakdown = SkillMinuteBreakdown(
        skill: baseSkill,
        totalMinutes: 120,
        sessionCount: 4,
        share: 0.5,
      );
      expect(day.totalMinutes, 90);
      expect(week.sessionCount, 6);
      expect(breakdown.share, 0.5);
    });

    test('DashboardSummary holds focusSkill and recentSessions', () {
      const summary = DashboardSummary(
        todayTotalMinutes: 40,
        todaySessionCount: 2,
        dailyTargetsHit: 1,
        dailyTargetsTotal: 2,
        overallLongestStreak: 5,
        focusSkill: baseSkill,
        focusSkillStats: null,
        recentSessions: <PracticeSession>[],
      );
      expect(summary.todayTotalMinutes, 40);
      expect(summary.overallLongestStreak, 5);
      expect(summary.focusSkill, baseSkill);
    });

    test('StreakInfo inequality detects differing current or longest streak', () {
      const a = StreakInfo(currentStreak: 3, longestStreak: 5);
      expect(a == const StreakInfo(currentStreak: 4, longestStreak: 5), isFalse);
      expect(a == const StreakInfo(currentStreak: 3, longestStreak: 6), isFalse);
    });
  });
}
