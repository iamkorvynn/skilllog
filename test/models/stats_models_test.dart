import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/models/stats_models.dart';

void main() {
  group('Stats models', () {
    test('SkillStats computes progress ratios and target met flags', () {
      const stats = SkillStats(
        skillId: 1,
        totalMinutes: 300,
        sessionCount: 6,
        averageMinutes: 50,
        currentStreak: 4,
        bestStreak: 7,
        minutesToday: 45,
        minutesThisWeek: 120,
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 240,
        practicedToday: true,
      );
      expect(stats.dailyProgress, 1.0);
      expect(stats.dailyTargetMet, isTrue);
      expect(stats.weeklyProgress, 0.5);
      expect(stats.weeklyTargetMet, isFalse);
    });

    test('SkillStats handles zero targets safely without division by zero', () {
      const stats = SkillStats(
        skillId: 1,
        totalMinutes: 30,
        sessionCount: 1,
        averageMinutes: 30,
        currentStreak: 1,
        bestStreak: 1,
        minutesToday: 30,
        minutesThisWeek: 30,
        dailyTargetMinutes: 0,
        weeklyTargetMinutes: 0,
        practicedToday: true,
      );
      expect(stats.dailyProgress, 0.0);
      expect(stats.weeklyProgress, 0.0);
      expect(stats.dailyTargetMet, isFalse);
      expect(stats.weeklyTargetMet, isFalse);
    });

    test('GlobalStats.empty has all zeroed counts and empty lists', () {
      expect(GlobalStats.empty.totalMinutes, 0);
      expect(GlobalStats.empty.totalSessions, 0);
      expect(GlobalStats.empty.averageSessionLength, 0);
      expect(GlobalStats.empty.bestDay, isNull);
      expect(GlobalStats.empty.overallLongestStreak, 0);
      expect(GlobalStats.empty.minutesPerSkill, isEmpty);
      expect(GlobalStats.empty.weeklyMinutesLast8Weeks, isEmpty);
      expect(GlobalStats.empty.monthlyTotals, isEmpty);
    });

    test('MonthlyTotal monthStartLocal points to 1st of month', () {
      const total = MonthlyTotal(
        year: 2026,
        month: 12,
        totalMinutes: 200,
        sessionCount: 5,
      );
      expect(total.monthStartLocal, DateTime(2026, 12, 1));
    });

    test('SkillStats clamps progress ratios at 1.0 when exceeding targets', () {
      const stats = SkillStats(
        skillId: 2,
        totalMinutes: 500,
        sessionCount: 5,
        averageMinutes: 100,
        currentStreak: 5,
        bestStreak: 5,
        minutesToday: 90,
        minutesThisWeek: 400,
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 200,
        practicedToday: true,
      );
      expect(stats.dailyProgress, 1.0);
      expect(stats.weeklyProgress, 1.0);
      expect(stats.dailyTargetMet, isTrue);
      expect(stats.weeklyTargetMet, isTrue);
    });

    test('StreakInfo.zero equality and hashCode hold', () {
      const zero = StreakInfo(currentStreak: 0, longestStreak: 0);
      expect(zero, StreakInfo.zero);
      expect(zero.hashCode, StreakInfo.zero.hashCode);
      expect(const StreakInfo(currentStreak: 1, longestStreak: 2), isNot(zero));
    });
  });
}
