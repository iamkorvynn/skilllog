import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/duration_formatter.dart';
import '../models/skill.dart';
import '../models/stats_models.dart';
import '../state/skill_log_controller.dart';
import '../state/timer_controller.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/progress_ring.dart';
import '../widgets/session_tile.dart';
import '../widgets/skill_icon_avatar.dart';
import '../widgets/stat_kpi_card.dart';
import '../widgets/streak_badge.dart';
import 'add_edit_skill_screen.dart';
import 'log_session_screen.dart';
import 'sessions_screen.dart';
import 'skill_detail_screen.dart';

/// Main overview showing today's progress, targets hit, streaks, focus skill, and quick actions.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.timerController,
    this.onNavigateToTimer,
    this.onNavigateToSkills,
  });

  final SkillLogController controller;
  final TimerController timerController;
  final VoidCallback? onNavigateToTimer;
  final VoidCallback? onNavigateToSkills;

  Future<void> _openAddSkill(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => AddEditSkillScreen(controller: controller),
      ),
    );
  }

  Future<void> _openQuickLog(BuildContext context, {int? skillId}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => LogSessionScreen(
          controller: controller,
          initialSkillId: skillId,
        ),
      ),
    );
  }

  void _openQuickTimer(BuildContext context, {int? skillId}) {
    if (skillId != null &&
        timerController.isIdle &&
        !timerController.hasElapsedTime) {
      timerController.selectSkill(skillId);
    }
    onNavigateToTimer?.call();
  }

  Future<void> _openSessions(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SessionsScreen(controller: controller),
      ),
    );
  }

  Future<void> _openSkillDetail(BuildContext context, Skill skill) async {
    if (skill.id == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SkillDetailScreen(
          controller: controller,
          timerController: timerController,
          skillId: skill.id!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final summary = controller.dashboardSummary;
        final skills = controller.skills;
        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: const Text('SkillLog'),
            actions: [
              IconButton(
                key: const ValueKey('dashboard_search_sessions_button'),
                tooltip: 'Search sessions',
                onPressed: () => _openSessions(context),
                icon: const Icon(Icons.search_rounded),
              ),
            ],
          ),
          body: skills.isEmpty
              ? EmptyStateView(
                  icon: Icons.bolt_rounded,
                  title: 'Ready for Day 1',
                  subtitle:
                      'SkillLog starts completely empty. Add your first skill to track sessions, targets, and streaks.',
                  actionLabel: 'Add Your First Skill',
                  onAction: () => _openAddSkill(context),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Today's summary + quick actions
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Today\'s Practice',
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        DurationFormatter.formatMinutes(
                                          summary.todayTotalMinutes,
                                        ),
                                        key: const ValueKey(
                                          'dashboard_today_minutes',
                                        ),
                                        style: theme.textTheme.headlineMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                    ],
                                  ),
                                  StreakBadge(
                                    days: summary.overallLongestStreak,
                                    label: 'best',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: StatKpiCard(
                                      label: 'Daily Targets Hit',
                                      value:
                                          '${summary.dailyTargetsHit} / ${summary.dailyTargetsTotal}',
                                      icon: Icons.flag_rounded,
                                      accentColor: AppColors.teal,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: StatKpiCard(
                                      label: 'Today\'s Sessions',
                                      value: '${summary.todaySessionCount}',
                                      icon: Icons.check_circle_outline_rounded,
                                      accentColor: AppColors.amber,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: FilledButton.icon(
                                      key: const ValueKey(
                                        'dashboard_quick_log_button',
                                      ),
                                      onPressed: () => _openQuickLog(
                                        context,
                                        skillId: summary.focusSkill?.id,
                                      ),
                                      icon: const Icon(Icons.add_rounded),
                                      label: const Text('Quick Log'),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: FilledButton.tonalIcon(
                                      key: const ValueKey(
                                        'dashboard_quick_timer_button',
                                      ),
                                      onPressed: () => _openQuickTimer(
                                        context,
                                        skillId: summary.focusSkill?.id,
                                      ),
                                      icon: const Icon(Icons.timer_rounded),
                                      label: const Text('Quick Timer'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      if (summary.focusSkill != null &&
                          summary.focusSkillStats != null) ...[
                        const SizedBox(height: 18),
                        Text(
                          'Current Focus',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _FocusSkillCard(
                          skill: summary.focusSkill!,
                          stats: summary.focusSkillStats!,
                          onTap: () =>
                              _openSkillDetail(context, summary.focusSkill!),
                          onQuickLog: () => _openQuickLog(
                            context,
                            skillId: summary.focusSkill!.id,
                          ),
                          onQuickTimer: () => _openQuickTimer(
                            context,
                            skillId: summary.focusSkill!.id,
                          ),
                        ),
                      ],

                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Active Streaks',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (onNavigateToSkills != null)
                            TextButton(
                              onPressed: onNavigateToSkills,
                              child: const Text('All Skills'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...skills.map((skill) {
                        final stats = controller.statsForSkill(skill);
                        final accent = skill.color;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Card(
                            child: ListTile(
                              onTap: () => _openSkillDetail(context, skill),
                              leading: SkillIconAvatar(
                                iconKey: skill.iconKey,
                                color: accent,
                              ),
                              title: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      skill.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  if (stats.dailyTargetMet) ...[
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      size: 16,
                                      color: AppColors.teal,
                                    ),
                                  ],
                                ],
                              ),
                              subtitle: Text(
                                skill.dailyTargetMinutes > 0
                                    ? 'Today: ${DurationFormatter.formatMinutes(stats.minutesToday)} / ${DurationFormatter.formatMinutes(skill.dailyTargetMinutes)}'
                                    : 'Today: ${DurationFormatter.formatMinutes(stats.minutesToday)}',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  StreakBadge(
                                    days: stats.currentStreak,
                                    compact: true,
                                  ),
                                  const SizedBox(width: 4),
                                  IconButton(
                                    tooltip: 'Timer',
                                    onPressed: () => _openQuickTimer(
                                      context,
                                      skillId: skill.id,
                                    ),
                                    icon: Icon(
                                      Icons.timer_outlined,
                                      color: accent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),

                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Recent Sessions',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextButton(
                            key: const ValueKey('view_all_sessions_button'),
                            onPressed: () => _openSessions(context),
                            child: const Text('View All'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (summary.recentSessions.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.history_rounded,
                                  color: colors.onSurfaceVariant,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'No sessions logged yet. Tap Quick Log or Quick Timer to start.',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ...summary.recentSessions.map((session) {
                          final skill = controller.skillById(session.skillId);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: SessionTile(
                              session: session,
                              skill: skill,
                              onEdit: () async {
                                await Navigator.of(context).push(
                                  MaterialPageRoute<bool>(
                                    builder: (_) => LogSessionScreen(
                                      controller: controller,
                                      existingSession: session,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        }),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

class _FocusSkillCard extends StatelessWidget {
  const _FocusSkillCard({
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
    final accent = skill.color;
    final pct = skill.dailyTargetMinutes > 0
        ? (stats.dailyProgress * 100).round()
        : 0;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              ProgressRing(
                progress: stats.dailyProgress,
                color: accent,
                size: 68,
                strokeWidth: 7,
                child: Text(
                  skill.dailyTargetMinutes > 0 ? '$pct%' : '★',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      skill.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${skill.category} · ${DurationFormatter.formatMinutes(stats.minutesToday)} today',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    StreakBadge(
                      days: stats.currentStreak,
                      label: 'streak',
                      compact: true,
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  IconButton(
                    tooltip: 'Log',
                    onPressed: onQuickLog,
                    icon: const Icon(Icons.add_circle_outline_rounded),
                  ),
                  IconButton(
                    tooltip: 'Timer',
                    onPressed: onQuickTimer,
                    icon: Icon(Icons.timer_outlined, color: accent),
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
