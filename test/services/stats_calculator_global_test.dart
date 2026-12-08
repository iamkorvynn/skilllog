import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/core/utils/date_utils.dart';
import 'package:skilllog/models/practice_session.dart';
import 'package:skilllog/models/skill.dart';
import 'package:skilllog/models/stats_models.dart';
import 'package:skilllog/services/stats_calculator.dart';

Skill _skill(int id, String name) => Skill(
  id: id,
  name: name,
  category: 'Other',
  colorValue: 0xFFF59E0B,
  iconKey: 'star',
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
    rating: 5,
    createdAtMs: ms,
  );
}

void main() {
  final now = DateTime(2026, 12, 8, 12, 0);

  group('StatsCalculator.computeGlobalStats', () {
    test('returns GlobalStats.empty when there are no sessions', () {
      final result = StatsCalculator.computeGlobalStats(
        [_skill(1, 'Guitar')],
        const [],
        now: now,
      );
      expect(result, GlobalStats.empty);
    });

    test('computes totals, average, bestDay, and sorted skill breakdown', () {
      final skills = [
        _skill(1, 'Guitar'),
        _skill(2, 'Coding'),
        _skill(3, 'French'), // 0 sessions -> omitted from breakdown
      ];
      final sessions = [
        _session(1, DateTime(2026, 12, 6, 10, 0), 30),
        _session(2, DateTime(2026, 12, 6, 18, 0), 60), // Dec 6 total = 90m
        _session(1, DateTime(2026, 12, 7, 10, 0), 20),
        _session(1, DateTime(2026, 12, 8, 10, 0), 40),
      ];

      final stats = StatsCalculator.computeGlobalStats(
        skills,
        sessions,
        now: now,
      );
      expect(stats.totalMinutes, 150);
      expect(stats.totalSessions, 4);
      expect(stats.averageSessionLength, 37.5);
      expect(stats.bestDay?.dayLocal, DateTime(2026, 12, 6));
      expect(stats.bestDay?.totalMinutes, 90);
      expect(stats.bestDay?.sessionCount, 2);
      expect(stats.overallLongestStreak, 3); // Guitar Dec 6,7,8

      expect(stats.minutesPerSkill.length, 2);
      expect(stats.minutesPerSkill.first.skill.name, 'Guitar');
      expect(stats.minutesPerSkill.first.totalMinutes, 90);
      expect(stats.minutesPerSkill.first.share, closeTo(0.6, 0.001));
      expect(stats.minutesPerSkill.last.skill.name, 'Coding');
      expect(stats.minutesPerSkill.last.totalMinutes, 60);
    });

    test('bestDay tie-breaks equal minutes by choosing the more recent day', () {
      final skills = [_skill(1, 'Guitar')];
      final sessions = [
        _session(1, DateTime(2026, 12, 4, 10, 0), 45),
        _session(1, DateTime(2026, 12, 8, 10, 0), 45),
      ];
      final stats = StatsCalculator.computeGlobalStats(
        skills,
        sessions,
        now: now,
      );
      expect(stats.bestDay?.dayLocal, DateTime(2026, 12, 8));
      expect(stats.bestDay?.totalMinutes, 45);
    });

    test('ignores orphan sessions whose skill is absent from skills list in breakdown', () {
      final skills = [_skill(1, 'Guitar')];
      final sessions = [
        _session(1, DateTime(2026, 12, 8, 10, 0), 30),
        _session(999, DateTime(2026, 12, 8, 11, 0), 30),
      ];
      final stats = StatsCalculator.computeGlobalStats(
        skills,
        sessions,
        now: now,
      );
      expect(stats.totalMinutes, 60);
      expect(stats.minutesPerSkill.length, 1);
      expect(stats.minutesPerSkill.single.skill.id, 1);
    });
  });
}
