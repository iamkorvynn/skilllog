/// Streak counts for a skill or across practice history.
class StreakInfo {
  const StreakInfo({
    required this.currentStreak,
    required this.longestStreak,
  });

  final int currentStreak;
  final int longestStreak;

  static const StreakInfo zero = StreakInfo(currentStreak: 0, longestStreak: 0);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is StreakInfo &&
            other.currentStreak == currentStreak &&
            other.longestStreak == longestStreak);
  }

  @override
  int get hashCode => Object.hash(currentStreak, longestStreak);
}

/// Aggregated statistics and target progress for a single skill.
class SkillStats {
  const SkillStats({
    required this.skillId,
    required this.totalMinutes,
    required this.sessionCount,
    required this.averageMinutes,
    required this.currentStreak,
    required this.bestStreak,
    required this.minutesToday,
    required this.minutesThisWeek,
    required this.dailyTargetMinutes,
    required this.weeklyTargetMinutes,
    required this.practicedToday,
  });

  final int skillId;
  final int totalMinutes;
  final int sessionCount;
  final double averageMinutes;
  final int currentStreak;
  final int bestStreak;
  final int minutesToday;
  final int minutesThisWeek;
  final int dailyTargetMinutes;
  final int weeklyTargetMinutes;
  final bool practicedToday;

  double get dailyProgress => dailyTargetMinutes <= 0
      ? 0.0
      : (minutesToday / dailyTargetMinutes).clamp(0.0, 1.0);

  double get weeklyProgress => weeklyTargetMinutes <= 0
      ? 0.0
      : (minutesThisWeek / weeklyTargetMinutes).clamp(0.0, 1.0);

  bool get dailyTargetMet =>
      dailyTargetMinutes > 0 && minutesToday >= dailyTargetMinutes;

  bool get weeklyTargetMet =>
      weeklyTargetMinutes > 0 && minutesThisWeek >= weeklyTargetMinutes;
}
