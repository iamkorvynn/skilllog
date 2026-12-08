import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/date_utils.dart';
import '../core/utils/duration_formatter.dart';
import '../state/skill_log_controller.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/monthly_totals_card.dart';
import '../widgets/skill_breakdown_list.dart';
import '../widgets/stat_kpi_card.dart';
import '../widgets/weekly_bar_chart.dart';
import 'sessions_screen.dart';

/// Analytics screen showing global practice totals, best day, skill share, 8-week chart, and monthly totals.
class StatsScreen extends StatelessWidget {
  const StatsScreen({
    super.key,
    required this.controller,
  });

  final SkillLogController controller;

  Future<void> _openSessions(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SessionsScreen(controller: controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final stats = controller.globalStats;
        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Stats & History'),
            actions: [
              IconButton(
                key: const ValueKey('stats_open_sessions_button'),
                tooltip: 'Session log & search',
                onPressed: () => _openSessions(context),
                icon: const Icon(Icons.list_alt_rounded),
              ),
            ],
          ),
          body: stats.totalSessions == 0
              ? EmptyStateView(
                  icon: Icons.bar_chart_rounded,
                  title: 'No practice data yet',
                  subtitle:
                      'Log your first session to unlock totals, best day, 8-week trends, and monthly breakdowns.',
                  actionLabel: controller.skills.isNotEmpty
                      ? 'Open Session Log'
                      : null,
                  onAction: controller.skills.isNotEmpty
                      ? () => _openSessions(context)
                      : null,
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.48,
                        children: [
                          StatKpiCard(
                            label: 'Total Practice',
                            value: DurationFormatter.formatMinutes(
                              stats.totalMinutes,
                            ),
                            icon: Icons.schedule_rounded,
                            accentColor: AppColors.amber,
                          ),
                          StatKpiCard(
                            label: 'Total Sessions',
                            value: '${stats.totalSessions}',
                            icon: Icons.check_circle_outline_rounded,
                            accentColor: AppColors.teal,
                          ),
                          StatKpiCard(
                            label: 'Avg Session',
                            value: DurationFormatter.formatMinutes(
                              stats.averageSessionLength.round(),
                            ),
                            icon: Icons.av_timer_rounded,
                            accentColor: AppColors.amber,
                          ),
                          StatKpiCard(
                            label: 'Longest Streak',
                            value: '${stats.overallLongestStreak}d',
                            icon: Icons.local_fire_department_rounded,
                            accentColor: AppColors.streakFlame,
                          ),
                        ],
                      ),
                      if (stats.bestDay != null) ...[
                        const SizedBox(height: 12),
                        StatKpiCard(
                          label: 'Best Practice Day',
                          value: DurationFormatter.formatMinutes(
                            stats.bestDay!.totalMinutes,
                          ),
                          subtitle:
                              '${SkillDateUtils.formatShortDate(stats.bestDay!.dayLocal)} · ${stats.bestDay!.sessionCount} session${stats.bestDay!.sessionCount == 1 ? '' : 's'}',
                          icon: Icons.emoji_events_rounded,
                          accentColor: AppColors.amberBright,
                        ),
                      ],
                      const SizedBox(height: 14),
                      SkillBreakdownList(items: stats.minutesPerSkill),
                      const SizedBox(height: 14),
                      WeeklyBarChart(weeks: stats.weeklyMinutesLast8Weeks),
                      const SizedBox(height: 14),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Weekly Minutes (Last 8 Weeks)',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 10),
                              ...stats.weeklyMinutesLast8Weeks.reversed.map((w) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Week of ${SkillDateUtils.formatShortDate(w.weekStartLocal)}',
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                      Text(
                                        '${DurationFormatter.formatMinutes(w.totalMinutes)} (${w.sessionCount})',
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                              color: colors.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      MonthlyTotalsCard(months: stats.monthlyTotals),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          key: const ValueKey('stats_search_sessions_cta'),
                          onPressed: () => _openSessions(context),
                          icon: const Icon(Icons.search_rounded),
                          label: const Text('Search & Filter All Sessions'),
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
