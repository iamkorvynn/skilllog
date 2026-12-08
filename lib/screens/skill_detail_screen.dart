import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/duration_formatter.dart';
import '../models/practice_session.dart';
import '../models/skill.dart';
import '../state/skill_log_controller.dart';
import '../state/timer_controller.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/progress_ring.dart';
import '../widgets/session_tile.dart';
import '../widgets/skill_icon_avatar.dart';
import '../widgets/stat_kpi_card.dart';
import '../widgets/streak_badge.dart';
import 'add_edit_skill_screen.dart';
import 'log_session_screen.dart';
import 'timer_screen.dart';

/// Detailed skill view with streaks, daily/weekly targets, stats, and session history.
class SkillDetailScreen extends StatefulWidget {
  const SkillDetailScreen({
    super.key,
    required this.controller,
    required this.timerController,
    required this.skillId,
  });

  final SkillLogController controller;
  final TimerController timerController;
  final int skillId;

  @override
  State<SkillDetailScreen> createState() => _SkillDetailScreenState();
}

class _SkillDetailScreenState extends State<SkillDetailScreen> {
  String _sessionSearch = '';

  Future<void> _editSkill(Skill skill) async {
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => AddEditSkillScreen(
          controller: widget.controller,
          existingSkill: skill,
        ),
      ),
    );
  }

  Future<void> _deleteSkill(Skill skill) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete ${skill.name}?',
      message:
          'This will permanently delete this skill and all of its practice sessions.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed || !mounted || skill.id == null) return;
    await widget.controller.deleteSkill(skill.id!);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _logManual(Skill skill) async {
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => LogSessionScreen(
          controller: widget.controller,
          initialSkillId: skill.id,
        ),
      ),
    );
  }

  Future<void> _openTimer(Skill skill) async {
    if (widget.timerController.isIdle && !widget.timerController.hasElapsedTime) {
      widget.timerController.selectSkill(skill.id);
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TimerScreen(
          controller: widget.controller,
          timerController: widget.timerController,
        ),
      ),
    );
  }

  Future<void> _editSession(PracticeSession session) async {
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => LogSessionScreen(
          controller: widget.controller,
          existingSession: session,
        ),
      ),
    );
  }

  Future<void> _deleteSession(PracticeSession session) async {
    if (session.id == null) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete session?',
      message: 'Removing this session recomputes your streaks and totals.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed) return;
    await widget.controller.deleteSession(session.id!);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final skill = widget.controller.skillById(widget.skillId);
        if (skill == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Skill')),
            body: const EmptyStateView(
              icon: Icons.layers_clear_rounded,
              title: 'Skill not found',
              subtitle: 'This skill may have been deleted.',
            ),
          );
        }

        final stats = widget.controller.statsForSkill(skill);
        final allSkillSessions = widget.controller.sessionsForSkill(skill.id!);
        final query = _sessionSearch.trim().toLowerCase();
        final visibleSessions = query.isEmpty
            ? allSkillSessions
            : allSkillSessions
                .where((s) => s.notes.toLowerCase().contains(query))
                .toList();

        final theme = Theme.of(context);
        final accent = skill.color;

        return Scaffold(
          appBar: AppBar(
            title: Text(skill.name),
            actions: [
              IconButton(
                key: const ValueKey('edit_skill_action'),
                tooltip: 'Edit skill',
                onPressed: () => _editSkill(skill),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                key: const ValueKey('delete_skill_action'),
                tooltip: 'Delete skill',
                onPressed: () => _deleteSkill(skill),
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            SkillIconAvatar(
                              iconKey: skill.iconKey,
                              color: accent,
                              size: 52,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    skill.name,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    skill.category,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FilterChip(
                              key: const ValueKey('detail_focus_toggle'),
                              avatar: Icon(
                                skill.isFocus
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                size: 18,
                                color: skill.isFocus
                                    ? AppColors.amber
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                              label: Text(skill.isFocus ? 'Focus' : 'Set Focus'),
                              selected: skill.isFocus,
                              onSelected: (_) {
                                if (skill.isFocus) {
                                  widget.controller.clearFocusSkill();
                                } else {
                                  widget.controller.setFocusSkill(skill.id!);
                                }
                              },
                            ),
                          ],
                        ),
                        if (skill.notes.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            skill.notes,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            StreakBadge(
                              days: stats.currentStreak,
                              label: 'current',
                            ),
                            StreakBadge(
                              days: stats.bestStreak,
                              label: 'best',
                            ),
                            if (allSkillSessions.isNotEmpty)
                              Chip(
                                visualDensity: VisualDensity.compact,
                                avatar: const Icon(
                                  Icons.star_rounded,
                                  size: 16,
                                  color: AppColors.amber,
                                ),
                                label: Text(
                                  'Avg ${(allSkillSessions.fold<int>(0, (sum, s) => sum + s.rating) / allSkillSessions.length).toStringAsFixed(1)}',
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        key: const ValueKey('detail_quick_log'),
                        onPressed: () => _logManual(skill),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Log Session'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        key: const ValueKey('detail_quick_timer'),
                        onPressed: () => _openTimer(skill),
                        icon: const Icon(Icons.timer_rounded),
                        label: const Text('Start Timer'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _TargetRingCard(
                        title: 'Daily Target',
                        logged: stats.minutesToday,
                        target: skill.dailyTargetMinutes,
                        progress: stats.dailyProgress,
                        color: accent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TargetRingCard(
                        title: 'Weekly Target',
                        logged: stats.minutesThisWeek,
                        target: skill.weeklyTargetMinutes,
                        progress: stats.weeklyProgress,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.55,
                  children: [
                    StatKpiCard(
                      label: 'Total Time',
                      value: DurationFormatter.formatMinutes(stats.totalMinutes),
                      icon: Icons.schedule_rounded,
                      accentColor: accent,
                    ),
                    StatKpiCard(
                      label: 'Sessions',
                      value: '${stats.sessionCount}',
                      icon: Icons.check_circle_outline_rounded,
                      accentColor: theme.colorScheme.secondary,
                    ),
                    StatKpiCard(
                      label: 'Avg Session',
                      value: DurationFormatter.formatMinutes(
                        stats.averageMinutes.round(),
                      ),
                      icon: Icons.av_timer_rounded,
                      accentColor: accent,
                    ),
                    StatKpiCard(
                      label: 'Best Streak',
                      value: '${stats.bestStreak}d',
                      icon: Icons.local_fire_department_rounded,
                      accentColor: AppColors.streakFlame,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Sessions (${allSkillSessions.length})',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (allSkillSessions.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  TextField(
                    key: const ValueKey('detail_session_search'),
                    decoration: const InputDecoration(
                      hintText: 'Search notes in this skill...',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                    onChanged: (value) => setState(() => _sessionSearch = value),
                  ),
                ],
                const SizedBox(height: 12),
                if (visibleSessions.isEmpty)
                  EmptyStateView(
                    icon: Icons.history_rounded,
                    title: allSkillSessions.isEmpty
                        ? 'No sessions logged yet'
                        : 'No matching sessions',
                    subtitle: allSkillSessions.isEmpty
                        ? 'Log a manual session or start the timer to build your streak.'
                        : 'Try clearing your search query.',
                  )
                else
                  ...visibleSessions.map(
                    (session) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SessionTile(
                        session: session,
                        skill: skill,
                        onEdit: () => _editSession(session),
                        onDelete: () => _deleteSession(session),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TargetRingCard extends StatelessWidget {
  const _TargetRingCard({
    required this.title,
    required this.logged,
    required this.target,
    required this.progress,
    required this.color,
  });

  final String title;
  final int logged;
  final int target;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = target <= 0 ? 0 : (progress * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Text(
              title,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            ProgressRing(
              progress: progress,
              color: color,
              size: 74,
              strokeWidth: 7,
              child: Text(
                target <= 0 ? '—' : '$pct%',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              target <= 0
                  ? DurationFormatter.formatMinutes(logged)
                  : '${DurationFormatter.formatMinutes(logged)} / ${DurationFormatter.formatMinutes(target)}',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (target > 0 && logged >= target) ...[
              const SizedBox(height: 4),
              Text(
                'Goal Met',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.teal,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
