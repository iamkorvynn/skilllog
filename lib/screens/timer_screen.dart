import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/duration_formatter.dart';
import '../models/practice_session.dart';
import '../models/skill.dart';
import '../state/skill_log_controller.dart';
import '../state/timer_controller.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/progress_ring.dart';
import '../widgets/rating_selector.dart';
import '../widgets/skill_icon_avatar.dart';

/// Live stopwatch screen for practising a selected skill and saving elapsed time.
class TimerScreen extends StatefulWidget {
  const TimerScreen({
    super.key,
    required this.controller,
    required this.timerController,
    this.onAddSkillRequested,
  });

  final SkillLogController controller;
  final TimerController timerController;
  final VoidCallback? onAddSkillRequested;

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  Skill? _resolveSelectedSkill(List<Skill> skills) {
    if (skills.isEmpty) return null;
    final currentId = widget.timerController.skillId;
    if (currentId != null) {
      for (final s in skills) {
        if (s.id == currentId) return s;
      }
    }
    return widget.controller.focusSkill ?? skills.first;
  }

  Future<void> _stopAndSave(Skill skill) async {
    final minutes = widget.timerController.stopAndGetMinutes();
    final elapsedText = DurationFormatter.formatStopwatch(
      widget.timerController.elapsed,
    );

    final result = await showModalBottomSheet<({int rating, String notes})>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _SaveTimerSessionSheet(
        skillName: skill.name,
        minutes: minutes,
        elapsedText: elapsedText,
      ),
    );

    if (result != null && skill.id != null) {
      await widget.controller.logSession(
        skillId: skill.id!,
        practicedAt: widget.controller.now,
        durationMinutes: minutes,
        notes: result.notes,
        rating: result.rating,
        source: SessionSource.timer,
      );
      widget.timerController.reset();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Saved ${DurationFormatter.formatMinutes(minutes)} for ${skill.name}',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.controller, widget.timerController]),
      builder: (context, _) {
        final skills = widget.controller.skills;
        if (skills.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Practice Timer')),
            body: EmptyStateView(
              icon: Icons.timer_rounded,
              title: 'No skills to time yet',
              subtitle:
                  'Add a skill first, then use the live stopwatch to track focused practice.',
              actionLabel:
                  widget.onAddSkillRequested != null ? 'Add Skill' : null,
              onAction: widget.onAddSkillRequested,
            ),
          );
        }

        final selectedSkill = _resolveSelectedSkill(skills)!;
        final stats = widget.controller.statsForSkill(selectedSkill);
        final elapsed = widget.timerController.elapsed;
        final liveTodayMinutes = stats.minutesToday + elapsed.inMinutes;
        final dailyTarget = selectedSkill.dailyTargetMinutes;
        final progress = dailyTarget <= 0
            ? 0.0
            : (liveTodayMinutes / dailyTarget).clamp(0.0, 1.0);
        final theme = Theme.of(context);
        final accent = selectedSkill.color;
        final canChangeSkill =
            widget.timerController.isIdle && !widget.timerController.hasElapsedTime;

        return Scaffold(
          appBar: AppBar(title: const Text('Practice Timer')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                DropdownButtonFormField<int>(
                  key: const ValueKey('timer_skill_dropdown'),
                  initialValue: selectedSkill.id,
                  decoration: const InputDecoration(labelText: 'Practising'),
                  items: skills
                      .map(
                        (s) => DropdownMenuItem<int>(
                          value: s.id,
                          child: Row(
                            children: [
                              SkillIconAvatar(
                                iconKey: s.iconKey,
                                color: s.color,
                                size: 28,
                              ),
                              const SizedBox(width: 10),
                              Text(s.name),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: canChangeSkill
                      ? (id) => widget.timerController.selectSkill(id)
                      : null,
                ),
                const SizedBox(height: 28),
                ProgressRing(
                  progress: progress,
                  color: accent,
                  size: 240,
                  strokeWidth: 12,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.timerController.isRunning
                            ? 'PRACTISING'
                            : (widget.timerController.isPaused
                                  ? 'PAUSED'
                                  : 'READY'),
                        style: theme.textTheme.labelMedium?.copyWith(
                          letterSpacing: 1.4,
                          fontWeight: FontWeight.w700,
                          color: widget.timerController.isRunning
                              ? accent
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        DurationFormatter.formatStopwatch(elapsed),
                        key: const ValueKey('timer_elapsed_text'),
                        style: theme.textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        dailyTarget > 0
                            ? 'Today: ${DurationFormatter.formatMinutes(liveTodayMinutes)} / ${DurationFormatter.formatMinutes(dailyTarget)}'
                            : 'Today: ${DurationFormatter.formatMinutes(liveTodayMinutes)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (dailyTarget > 0 && liveTodayMinutes >= dailyTarget) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Daily goal reached!',
                          key: const ValueKey('timer_goal_reached_label'),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.teal,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                if (widget.timerController.isIdle)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const ValueKey('timer_start_button'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: () => widget.timerController.start(
                        skillId: selectedSkill.id,
                      ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Start Practice'),
                    ),
                  )
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          key: const ValueKey('timer_pause_resume_button'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                          ),
                          onPressed: widget.timerController.isRunning
                              ? widget.timerController.pause
                              : widget.timerController.resume,
                          icon: Icon(
                            widget.timerController.isRunning
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                          ),
                          label: Text(
                            widget.timerController.isRunning
                                ? 'Pause'
                                : 'Resume',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          key: const ValueKey('timer_stop_save_button'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                          ),
                          onPressed: () => _stopAndSave(selectedSkill),
                          icon: const Icon(Icons.stop_rounded),
                          label: const Text('Stop & Save'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    key: const ValueKey('timer_reset_button'),
                    onPressed: widget.timerController.reset,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Reset Timer'),
                  ),
                ],
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _TimerStatMini(
                          label: 'Logged today',
                          value: DurationFormatter.formatMinutes(
                            stats.minutesToday,
                          ),
                        ),
                        _TimerStatMini(
                          label: 'Daily goal',
                          value: dailyTarget > 0
                              ? DurationFormatter.formatMinutes(dailyTarget)
                              : 'None',
                        ),
                        _TimerStatMini(
                          label: 'Streak',
                          value: '${stats.currentStreak}d',
                        ),
                      ],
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

class _SaveTimerSessionSheet extends StatefulWidget {
  const _SaveTimerSessionSheet({
    required this.skillName,
    required this.minutes,
    required this.elapsedText,
  });

  final String skillName;
  final int minutes;
  final String elapsedText;

  @override
  State<_SaveTimerSessionSheet> createState() => _SaveTimerSessionSheetState();
}

class _SaveTimerSessionSheetState extends State<_SaveTimerSessionSheet> {
  final TextEditingController _notesController = TextEditingController();
  int _rating = 4;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Save ${widget.skillName} Session',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Logged duration: ${DurationFormatter.formatMinutes(widget.minutes)} (${widget.elapsedText})',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            RatingSelector(
              rating: _rating,
              onChanged: (v) => setState(() => _rating = v),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('timer_save_notes_field'),
              controller: _notesController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Session notes (optional)',
                hintText: 'What did you practise?',
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const ValueKey('keep_timing_button'),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Keep Timing'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    key: const ValueKey('confirm_timer_save_button'),
                    onPressed: () => Navigator.of(context).pop((
                      rating: _rating,
                      notes: _notesController.text.trim(),
                    )),
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Save Session'),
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

class _TimerStatMini extends StatelessWidget {
  const _TimerStatMini({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
