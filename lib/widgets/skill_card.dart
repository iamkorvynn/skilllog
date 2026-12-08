import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/duration_formatter.dart';
import '../models/skill.dart';
import '../models/stats_models.dart';
import 'skill_icon_avatar.dart';
import 'streak_badge.dart';

/// Card displaying a skill's identity, focus state, streak, target bars, and quick actions.
class SkillCard extends StatelessWidget {
  const SkillCard({
    super.key,
    required this.skill,
    required this.stats,
    required this.onTap,
    required this.onQuickLog,
    required this.onQuickTimer,
  });

  final Skill skill;
  final SkillStats stats;
  final VoidCallback onTap;
  final VoidCallback onQuickLog;
  final VoidCallback onQuickTimer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = skill.color;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SkillIconAvatar(iconKey: skill.iconKey, color: accent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                skill.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (skill.isFocus) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.amber.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'FOCUS',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.amber,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          skill.category,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StreakBadge(days: stats.currentStreak, compact: true),
                ],
              ),
              const SizedBox(height: 14),
              if (skill.dailyTargetMinutes > 0) ...[
                _TargetProgressLine(
                  label: 'Today',
                  loggedMinutes: stats.minutesToday,
                  targetMinutes: skill.dailyTargetMinutes,
                  progress: stats.dailyProgress,
                  color: accent,
                ),
                const SizedBox(height: 8),
              ],
              if (skill.weeklyTargetMinutes > 0) ...[
                _TargetProgressLine(
                  label: 'Week',
                  loggedMinutes: stats.minutesThisWeek,
                  targetMinutes: skill.weeklyTargetMinutes,
                  progress: stats.weeklyProgress,
                  color: colors.secondary,
                ),
                const SizedBox(height: 10),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${DurationFormatter.formatMinutes(stats.totalMinutes)} total · ${stats.sessionCount} sessions',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Quick log',
                        onPressed: onQuickLog,
                        icon: const Icon(Icons.add_circle_outline_rounded),
                      ),
                      IconButton(
                        tooltip: 'Start timer',
                        onPressed: onQuickTimer,
                        icon: Icon(Icons.timer_outlined, color: accent),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TargetProgressLine extends StatelessWidget {
  const _TargetProgressLine({
    required this.label,
    required this.loggedMinutes,
    required this.targetMinutes,
    required this.progress,
    required this.color,
  });

  final String label;
  final int loggedMinutes;
  final int targetMinutes;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              '${DurationFormatter.formatMinutes(loggedMinutes)} / ${DurationFormatter.formatMinutes(targetMinutes)}',
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
