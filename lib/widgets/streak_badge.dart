import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

/// Displays a streak flame icon and day count pill.
class StreakBadge extends StatelessWidget {
  const StreakBadge({
    super.key,
    required this.days,
    this.label,
    this.compact = false,
  });

  final int days;
  final String? label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = days > 0;
    final tint = active
        ? AppColors.streakFlame
        : theme.colorScheme.onSurfaceVariant;
    final bg = active
        ? AppColors.streakFlame.withValues(alpha: 0.15)
        : theme.colorScheme.surfaceContainerHighest;

    final text = label != null
        ? '$days${compact ? 'd' : ' day${days == 1 ? '' : 's'}'} $label'
        : '$days${compact ? 'd' : ' day${days == 1 ? '' : 's'}'}';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: active
              ? AppColors.streakFlame.withValues(alpha: 0.45)
              : theme.colorScheme.outline.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            size: compact ? 15 : 17,
            color: tint,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: theme.textTheme.labelMedium?.copyWith(
              color: active ? tint : theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
