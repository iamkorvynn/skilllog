import 'package:material_ui/material_ui.dart';

import '../core/utils/date_utils.dart';
import '../core/utils/duration_formatter.dart';
import '../models/practice_session.dart';
import '../models/skill.dart';
import 'rating_selector.dart';
import 'skill_icon_avatar.dart';

/// List card for displaying a logged [PracticeSession] with edit and delete controls.
class SessionTile extends StatelessWidget {
  const SessionTile({
    super.key,
    required this.session,
    this.skill,
    this.onEdit,
    this.onDelete,
  });

  final PracticeSession session;
  final Skill? skill;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = skill?.color ?? colors.primary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkillIconAvatar(
              iconKey: skill?.iconKey ?? 'star',
              color: accent,
              size: 40,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          skill?.name ?? 'Practice Session',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          DurationFormatter.formatMinutes(session.durationMinutes),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        SkillDateUtils.formatDateTimeFromUtcMillis(
                          session.practicedAtMs,
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      RatingBadge(rating: session.rating),
                      if (session.source == SessionSource.timer)
                        Text(
                          'Timer',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                  if (session.notes.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      session.notes,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ],
              ),
            ),
            if (onEdit != null || onDelete != null)
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onEdit != null)
                    IconButton(
                      tooltip: 'Edit session',
                      visualDensity: VisualDensity.compact,
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined, size: 19),
                    ),
                  if (onDelete != null)
                    IconButton(
                      tooltip: 'Delete session',
                      visualDensity: VisualDensity.compact,
                      onPressed: onDelete,
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        size: 19,
                        color: colors.error,
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
