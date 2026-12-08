import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/core/utils/date_utils.dart';
import 'package:skilllog/models/practice_session.dart';
import 'package:skilllog/models/skill.dart';
import 'package:skilllog/services/stats_calculator.dart';

Skill _skill(int id) => Skill(
  id: id,
  name: 'Guitar',
  category: 'Music',
  colorValue: 0xFFF59E0B,
  iconKey: 'music_note',
  dailyTargetMinutes: 30,
  weeklyTargetMinutes: 150,
  createdAtMs: 1700000000000,
  updatedAtMs: 1700000000000,
);

PracticeSession _session(int skillId, DateTime dt, int minutes) {
  final ms = SkillDateUtils.toUtcMillis(dt);
  return PracticeSession(
    skillId: skillId,
    practicedAtMs: ms,
    durationMinutes: minutes,
    rating: 4,
    createdAtMs: ms,
  );
}

void main() {
  final now = DateTime(2026, 12, 8, 18, 0);

  group('StatsCalculator.computeSkillStats', () {
    test('returns zeros when skill has no sessions', () {
      final stats = StatsCalculator.computeSkillStats(
        _skill(1),
        const [],
        now: now,
      );
      expect(stats.totalMinutes, 0);
      expect(stats.sessionCount, 0);
      expect(stats.averageMinutes, 0);
      expect(stats.currentStreak, 0);
      expect(stats.bestStreak, 0);
      expect(stats.minutesToday, 0);
      expect(stats.minutesThisWeek, 0);
      expect(stats.practicedToday, isFalse);
    });

    test('computes totals, averages, streaks, and targets accurately', () {
      final sessions = [
        _session(1, DateTime(2026, 12, 1, 9, 0), 40),
        _session(1, DateTime(2026, 12, 2, 9, 0), 20),
        _session(1, DateTime(2026, 12, 3, 9, 0), 30),
        _session(1, DateTime(2026, 12, 7, 10, 0), 50),
        _session(1, DateTime(2026, 12, 8, 11, 0), 35),
        // Other skill ignored
        _session(2, DateTime(2026, 12, 8, 12, 0), 100),
      ];

      final stats = StatsCalculator.computeSkillStats(
        _skill(1),
        sessions,
        now: now,
      );
      expect(stats.totalMinutes, 175);
      expect(stats.sessionCount, 5);
      expect(stats.averageMinutes, 35.0);
      expect(stats.currentStreak, 2);
      expect(stats.bestStreak, 3);
      expect(stats.minutesToday, 35);
      expect(stats.minutesThisWeek, 85);
      expect(stats.dailyTargetMet, isTrue);
      expect(stats.weeklyTargetMet, isFalse);
      expect(stats.practicedToday, isTrue);
    });

    test('handles unsaved skill without id safely', () {
      const unsaved = Skill(
        name: 'Draft',
        category: 'Other',
        colorValue: 0xFFF59E0B,
        iconKey: 'star',
        dailyTargetMinutes: 20,
        weeklyTargetMinutes: 100,
        createdAtMs: 1,
        updatedAtMs: 1,
      );
      final stats = StatsCalculator.computeSkillStats(unsaved, const [], now: now);
      expect(stats.skillId, -1);
      expect(stats.totalMinutes, 0);
      expect(stats.dailyTargetMinutes, 20);
      expect(stats.practicedToday, isFalse);
    });

    test('respects Sunday weekStartDay when computing minutesThisWeek', () {
      final sessions = [
        _session(1, DateTime(2026, 12, 6, 18, 0), 30), // Sunday
        _session(1, DateTime(2026, 12, 8, 10, 0), 25), // Tuesday
      ];
      final monStats = StatsCalculator.computeSkillStats(
        _skill(1),
        sessions,
        weekStartDay: DateTime.monday,
        now: now,
      );
      final sunStats = StatsCalculator.computeSkillStats(
        _skill(1),
        sessions,
        weekStartDay: DateTime.sunday,
        now: now,
      );
      expect(monStats.minutesThisWeek, 25);
      expect(sunStats.minutesThisWeek, 55);
    });
  });
}
