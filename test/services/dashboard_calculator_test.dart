import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/core/utils/date_utils.dart';
import 'package:skilllog/models/practice_session.dart';
import 'package:skilllog/models/skill.dart';
import 'package:skilllog/services/dashboard_calculator.dart';

Skill _skill(int id, String name, {int daily = 30, bool isFocus = false}) {
  return Skill(
    id: id,
    name: name,
    category: 'Music',
    colorValue: 0xFFF59E0B,
    iconKey: 'music_note',
    dailyTargetMinutes: daily,
    weeklyTargetMinutes: 150,
    isFocus: isFocus,
    createdAtMs: 1700000000000,
    updatedAtMs: 1700000000000,
  );
}

PracticeSession _session(int id, int skillId, DateTime dt, int minutes) {
  final ms = SkillDateUtils.toUtcMillis(dt);
  return PracticeSession(
    id: id,
    skillId: skillId,
    practicedAtMs: ms,
    durationMinutes: minutes,
    rating: 4,
    createdAtMs: ms,
  );
}

void main() {
  final now = DateTime(2026, 12, 8, 14, 0);

  group('DashboardCalculator.compute', () {
    test('returns empty summary when there are no skills or sessions', () {
      final summary = DashboardCalculator.compute(
        skills: const [],
        sessions: const [],
        now: now,
      );
      expect(summary.todayTotalMinutes, 0);
      expect(summary.todaySessionCount, 0);
      expect(summary.dailyTargetsHit, 0);
      expect(summary.dailyTargetsTotal, 0);
      expect(summary.overallLongestStreak, 0);
      expect(summary.focusSkill, isNull);
      expect(summary.focusSkillStats, isNull);
      expect(summary.recentSessions, isEmpty);
    });

    test('computes today totals, targets hit, focus skill, and recent limit', () {
      final skills = [
        _skill(1, 'Guitar', daily: 30, isFocus: true),
        _skill(2, 'Spanish', daily: 20),
      ];
      final sessions = [
        _session(1, 1, DateTime(2026, 12, 7, 10, 0), 25),
        _session(2, 1, DateTime(2026, 12, 8, 9, 0), 35),
        _session(3, 2, DateTime(2026, 12, 8, 12, 0), 10),
      ];

      final summary = DashboardCalculator.compute(
        skills: skills,
        sessions: sessions,
        now: now,
        recentLimit: 2,
      );

      expect(summary.todayTotalMinutes, 45);
      expect(summary.todaySessionCount, 2);
      expect(summary.dailyTargetsHit, 1);
      expect(summary.dailyTargetsTotal, 2);
      expect(summary.overallLongestStreak, 2);
      expect(summary.focusSkill?.name, 'Guitar');
      expect(summary.focusSkillStats?.minutesToday, 35);
      expect(summary.recentSessions.length, 2);
      expect(summary.recentSessions.first.id, 3);
    });

    test('leaves focusSkill null when no skill is marked as focus', () {
      final summary = DashboardCalculator.compute(
        skills: [_skill(1, 'Piano', daily: 0, isFocus: false)],
        sessions: [_session(1, 1, DateTime(2026, 12, 7, 10, 0), 40)],
        now: now,
      );
      expect(summary.focusSkill, isNull);
      expect(summary.focusSkillStats, isNull);
      expect(summary.todayTotalMinutes, 0);
      expect(summary.todaySessionCount, 0);
      expect(summary.dailyTargetsTotal, 0);
      expect(summary.overallLongestStreak, 1);
    });

    test('breaks practicedAtMs ties using higher session id first', () {
      final t = DateTime(2026, 12, 8, 10, 0);
      final summary = DashboardCalculator.compute(
        skills: [_skill(1, 'Guitar')],
        sessions: [
          _session(10, 1, t, 15),
          _session(20, 1, t, 25),
        ],
        now: now,
      );
      expect(summary.recentSessions.map((s) => s.id).toList(), [20, 10]);
      expect(summary.todayTotalMinutes, 40);
    });
  });
}
