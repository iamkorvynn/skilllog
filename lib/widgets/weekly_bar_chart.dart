import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/utils/date_utils.dart';
import '../core/utils/duration_formatter.dart';
import '../models/stats_models.dart';

/// Displays an 8-week bar visualization plus concise weekly minutes list.
class WeeklyBarChart extends StatelessWidget {
  const WeeklyBarChart({
    super.key,
    required this.weeks,
  });

  final List<WeeklyTotal> weeks;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final maxMinutes = weeks.fold<int>(
      0,
      (prev, w) => math.max(prev, w.totalMinutes),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Last 8 Weeks',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 136,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: weeks.map((week) {
                  final ratio = maxMinutes == 0
                      ? 0.0
                      : (week.totalMinutes / maxMinutes).clamp(0.0, 1.0);
                  final isCurrent = weeks.isNotEmpty && week == weeks.last;
                  final barColor = isCurrent ? colors.primary : colors.secondary;
                  final barHeight = week.totalMinutes == 0
                      ? 4.0
                      : (ratio * 84).clamp(8.0, 84.0);

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            week.totalMinutes == 0
                                ? '0'
                                : DurationFormatter.formatMinutes(week.totalMinutes),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            height: barHeight,
                            decoration: BoxDecoration(
                              color: week.totalMinutes == 0
                                  ? colors.surfaceContainerHighest
                                  : barColor,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            SkillDateUtils.formatMonthDay(week.weekStartLocal),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              fontWeight:
                                  isCurrent ? FontWeight.w700 : FontWeight.w500,
                              color: isCurrent
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
