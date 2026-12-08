import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

/// Interactive 1-5 self-rating selector for logging or editing a session.
class RatingSelector extends StatelessWidget {
  const RatingSelector({
    super.key,
    required this.rating,
    required this.onChanged,
  });

  final int rating;
  final ValueChanged<int> onChanged;

  static const Map<int, String> _labels = <int, String>{
    1: 'Rough',
    2: 'Slow',
    3: 'Steady',
    4: 'Focused',
    5: 'Flow',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Self-rating',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '$rating/5 · ${_labels[rating] ?? ''}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: AppColors.amber,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: List<Widget>.generate(5, (index) {
            final value = index + 1;
            final selected = value <= rating;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index == 4 ? 0 : 8),
                child: InkWell(
                  key: ValueKey('rating_star_$value'),
                  onTap: () => onChanged(value),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.amber.withValues(alpha: 0.18)
                          : theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected
                            ? AppColors.amber
                            : theme.colorScheme.outline,
                      ),
                    ),
                    child: Icon(
                      selected
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: selected
                          ? AppColors.amber
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

/// Compact read-only 1-5 rating pill shown on session tiles.
class RatingBadge extends StatelessWidget {
  const RatingBadge({super.key, required this.rating});

  final int rating;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.amber.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 14, color: AppColors.amber),
          const SizedBox(width: 3),
          Text(
            '$rating/5',
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.amber,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
