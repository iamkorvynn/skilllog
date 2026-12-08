import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/core/utils/date_utils.dart';
import 'package:skilllog/models/practice_session.dart';
import 'package:skilllog/models/skill.dart';
import 'package:skilllog/services/stats_calculator.dart';

Skill _skill(int id, String name, {int daily = 30, int weekly = 150}) => Skill(
  id: id,
  name: name,
  category: 'Coding',
  colorValue: 0xFF14B8A6,
  iconKey: 'code',
  dailyTargetMinutes: daily,
  weeklyTargetMinutes: weekly,
  createdAtMs: 1,
  updatedAtMs: 1,
);

PracticeSession _s(int skillId, DateTime dt, int minutes) {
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
  final now = DateTime(2026, 12, 8, 12, 0);

  group('StatsCalculator edge cases', () {
    test('computeSkillStats computes fractional averages accurately', () {
      final sessions = [
        _s(1, DateTime(2026, 12, 8, 9, 0), 10),
        _s(1, DateTime(2026, 12, 8, 10, 0), 15),
        _s(1, DateTime(2026, 12, 8, 11, 0), 20),
      ];
      final stats = StatsCalculator.computeSkillStats(_skill(1, 'Coding'), sessions, now: now);
      expect(stats.averageMinutes, 15.0);
      expect(stats.totalMinutes, 45);
      expect(stats.sessionCount, 3);
    });

    test('computeSkillStats sets practicedToday false when only past sessions exist', () {
      final sessions = [_s(1, DateTime(2026, 12, 7, 23, 59), 60)];
      final stats = StatsCalculator.computeSkillStats(_skill(1, 'Coding'), sessions, now: now);
      expect(stats.practicedToday, isFalse);
      expect(stats.minutesToday, 0);
      expect(stats.minutesThisWeek, 60);
    });

    test('computeSkillStats handles 0 daily and 0 weekly target without NaN', () {
      final stats = StatsCalculator.computeSkillStats(
        _skill(1, 'Free', daily: 0, weekly: 0),
        [_s(1, DateTime(2026, 12, 8, 10, 0), 40)],
        now: now,
      );
      expect(stats.dailyProgress, 0.0);
      expect(stats.weeklyProgress, 0.0);
      expect(stats.dailyTargetMet, isFalse);
      expect(stats.weeklyTargetMet, isFalse);
    });

    test('computeGlobalStats handles single session cleanly', () {
      final skills = [_skill(1, 'Rust')];
      final sessions = [_s(1, DateTime(2026, 12, 8, 10, 0), 25)];
      final g = StatsCalculator.computeGlobalStats(skills, sessions, now: now);
      expect(g.totalMinutes, 25);
      expect(g.totalSessions, 1);
      expect(g.averageSessionLength, 25.0);
      expect(g.bestDay?.totalMinutes, 25);
      expect(g.overallLongestStreak, 1);
      expect(g.minutesPerSkill.single.share, 1.0);
    });

    test('computeGlobalStats breakdown shares sum to 1.0 across 3 skills', () {
      final skills = [_skill(1, 'A'), _skill(2, 'B'), _skill(3, 'C')];
      final sessions = [
        _s(1, DateTime(2026, 12, 8, 9, 0), 50),
        _s(2, DateTime(2026, 12, 8, 10, 0), 30),
        _s(3, DateTime(2026, 12, 8, 11, 0), 20),
      ];
      final g = StatsCalculator.computeGlobalStats(skills, sessions, now: now);
      final sum = g.minutesPerSkill.fold<double>(0.0, (a, b) => a + b.share);
      expect(sum, closeTo(1.0, 0.0001));
      expect(g.minutesPerSkill.map((e) => e.skill.name).toList(), ['A', 'B', 'C']);
    });

    test('computeGlobalStats skips unsaved skills without id in breakdown', () {
      const unsaved = Skill(
        name: 'Draft',
        category: 'Other',
        colorValue: 0xFFF59E0B,
        iconKey: 'star',
        dailyTargetMinutes: 10,
        weeklyTargetMinutes: 50,
        createdAtMs: 1,
        updatedAtMs: 1,
      );
      final g = StatsCalculator.computeGlobalStats(
        [unsaved, _skill(1, 'Saved')],
        [_s(1, DateTime(2026, 12, 8, 9, 0), 30)],
        now: now,
      );
      expect(g.minutesPerSkill.length, 1);
      expect(g.minutesPerSkill.single.skill.name, 'Saved');
    });

    test('computeGlobalStats bestDay sums multiple skills practiced on same day', () {
      final skills = [_skill(1, 'A'), _skill(2, 'B')];
      final sessions = [
        _s(1, DateTime(2026, 12, 5, 9, 0), 40),
        _s(2, DateTime(2026, 12, 5, 19, 0), 50),
        _s(1, DateTime(2026, 12, 8, 9, 0), 80),
      ];
      final g = StatsCalculator.computeGlobalStats(skills, sessions, now: now);
      expect(g.bestDay?.dayLocal, DateTime(2026, 12, 5));
      expect(g.bestDay?.totalMinutes, 90);
      expect(g.bestDay?.sessionCount, 2);
    });

    test('computeWeeklyMinutesLast8Weeks excludes sessions just before earliest bucket', () {
      // Current Monday = Dec 7 2026 -> 7 weeks before = Oct 19 2026.
      final sessions = [
        _s(1, DateTime(2026, 10, 18, 23, 59), 100),
        _s(1, DateTime(2026, 10, 19, 0, 0), 25),
      ];
      final weeks = StatsCalculator.computeWeeklyMinutesLast8Weeks(
        sessions,
        weekStartDay: DateTime.monday,
        now: now,
      );
      expect(weeks.first.totalMinutes, 25);
    });

    test('computeWeeklyMinutesLast8Weeks excludes future sessions past current week', () {
      final sessions = [
        _s(1, DateTime(2026, 12, 13, 23, 59), 30),
        _s(1, DateTime(2026, 12, 14, 0, 0), 99),
      ];
      final weeks = StatsCalculator.computeWeeklyMinutesLast8Weeks(
        sessions,
        weekStartDay: DateTime.monday,
        now: now,
      );
      expect(weeks.last.totalMinutes, 30);
    });

    test('computeWeeklyMinutesLast8Weeks covers all 8 contiguous 7-day spans', () {
      final weeks = StatsCalculator.computeWeeklyMinutesLast8Weeks(const [], now: now);
      expect(weeks.length, 8);
      for (var i = 1; i < weeks.length; i++) {
        expect(
          SkillDateUtils.daysBetweenLocalDates(
            weeks[i - 1].weekStartLocal,
            weeks[i].weekStartLocal,
          ),
          7,
        );
      }
    });

    test('computeMonthlyTotals handles 12 consecutive months sorted newest first', () {
      final sessions = List<PracticeSession>.generate(
        12,
        (i) => _s(1, DateTime(2026, i + 1, 15, 12, 0), (i + 1) * 10),
      );
      final months = StatsCalculator.computeMonthlyTotals(sessions);
      expect(months.length, 12);
      expect(months.first.month, 12);
      expect(months.first.totalMinutes, 120);
      expect(months.last.month, 1);
      expect(months.last.totalMinutes, 10);
    });

    test('computeMonthlyTotals aggregates multiple sessions on first and last day of month', () {
      final sessions = [
        _s(1, DateTime(2026, 11, 1, 0, 1), 15),
        _s(1, DateTime(2026, 11, 30, 23, 59), 25),
      ];
      final months = StatsCalculator.computeMonthlyTotals(sessions);
      expect(months.single.year, 2026);
      expect(months.single.month, 11);
      expect(months.single.totalMinutes, 40);
      expect(months.single.sessionCount, 2);
    });

    test('computeSkillStats weeklyTargetMet flips true on exact weekly threshold', () {
      final sessions = [
        _s(1, DateTime(2026, 12, 7, 10, 0), 100),
        _s(1, DateTime(2026, 12, 8, 10, 0), 50),
      ];
      final stats = StatsCalculator.computeSkillStats(_skill(1, 'A', weekly: 150), sessions, now: now);
      expect(stats.weeklyTargetMet, isTrue);
      expect(stats.weeklyProgress, 1.0);
    });

    test('computeGlobalStats returns empty when skills exist without sessions', () {
      final g = StatsCalculator.computeGlobalStats([_skill(1, 'A')], const [], now: now);
      expect(g.totalSessions, 0);
      expect(g.minutesPerSkill, isEmpty);
    });

    test('computeSkillStats counts multiple sessions on same day toward minutesToday', () {
      final sessions = [
        _s(1, DateTime(2026, 12, 8, 6, 0), 12),
        _s(1, DateTime(2026, 12, 8, 12, 0), 18),
        _s(1, DateTime(2026, 12, 8, 22, 0), 20),
      ];
      final stats = StatsCalculator.computeSkillStats(_skill(1, 'A'), sessions, now: now);
      expect(stats.minutesToday, 50);
    });
  });
}
