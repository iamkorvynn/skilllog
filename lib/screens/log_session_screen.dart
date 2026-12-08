import 'package:material_ui/material_ui.dart';

import '../core/utils/date_utils.dart';
import '../core/utils/validators.dart';
import '../models/practice_session.dart';
import '../state/skill_log_controller.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/rating_selector.dart';

/// Form screen to log a new manual session or edit/delete an existing session.
///
/// Uses [SingleChildScrollView] + [Column] so every form field validates on save.
class LogSessionScreen extends StatefulWidget {
  const LogSessionScreen({
    super.key,
    required this.controller,
    this.initialSkillId,
    this.existingSession,
  });

  final SkillLogController controller;
  final int? initialSkillId;
  final PracticeSession? existingSession;

  @override
  State<LogSessionScreen> createState() => _LogSessionScreenState();
}

class _LogSessionScreenState extends State<LogSessionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _durationController;
  late final TextEditingController _notesController;

  int? _selectedSkillId;
  late DateTime _practicedAt;
  late int _rating;
  bool _saving = false;

  bool get _isEditing => widget.existingSession != null;

  static const List<int> _quickMinutes = <int>[15, 30, 45, 60];

  @override
  void initState() {
    super.initState();
    final existing = widget.existingSession;
    final skills = widget.controller.skills;

    _selectedSkillId = existing?.skillId ??
        widget.initialSkillId ??
        widget.controller.focusSkill?.id ??
        (skills.isNotEmpty ? skills.first.id : null);

    _practicedAt = existing != null
        ? SkillDateUtils.toLocalFromUtcMillis(existing.practicedAtMs)
        : widget.controller.now;

    _durationController = TextEditingController(
      text: (existing?.durationMinutes ?? 30).toString(),
    );
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _rating = existing?.rating ?? 4;
  }

  @override
  void dispose() {
    _durationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = widget.controller.now;
    final endOfToday = DateTime(now.year, now.month, now.day, 23, 59);
    final picked = await showDatePicker(
      context: context,
      initialDate: _practicedAt.isAfter(endOfToday) ? now : _practicedAt,
      firstDate: DateTime(2015),
      lastDate: endOfToday,
    );
    if (picked != null && mounted) {
      setState(() {
        _practicedAt = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _practicedAt.hour,
          _practicedAt.minute,
        );
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_practicedAt),
    );
    if (picked != null && mounted) {
      setState(() {
        _practicedAt = DateTime(
          _practicedAt.year,
          _practicedAt.month,
          _practicedAt.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    final skillId = _selectedSkillId;
    if (skillId == null) return;

    setState(() => _saving = true);
    final minutes = int.parse(_durationController.text.trim());

    try {
      if (_isEditing) {
        final updated = widget.existingSession!.copyWith(
          skillId: skillId,
          practicedAtMs: SkillDateUtils.toUtcMillis(_practicedAt),
          durationMinutes: minutes,
          notes: _notesController.text.trim(),
          rating: _rating,
        );
        await widget.controller.updateSession(updated);
      } else {
        await widget.controller.logSession(
          skillId: skillId,
          practicedAt: _practicedAt,
          durationMinutes: minutes,
          notes: _notesController.text.trim(),
          rating: _rating,
          source: SessionSource.manual,
        );
      }
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _delete() async {
    final existing = widget.existingSession;
    if (existing?.id == null || _saving) return;

    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete session?',
      message: 'This removes the logged minutes and recomputes your streaks.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _saving = true);
    try {
      await widget.controller.deleteSession(existing!.id!);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final skills = widget.controller.skills;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Session' : 'Log Practice Session'),
        actions: [
          if (_isEditing)
            IconButton(
              key: const ValueKey('delete_session_button'),
              tooltip: 'Delete session',
              onPressed: _saving ? null : _delete,
              icon: Icon(
                Icons.delete_outline_rounded,
                color: theme.colorScheme.error,
              ),
            ),
        ],
      ),
      body: skills.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Create a skill first before logging a practice session.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<int>(
                      key: const ValueKey('session_skill_dropdown'),
                      initialValue: _selectedSkillId,
                      decoration: const InputDecoration(labelText: 'Skill'),
                      items: skills
                          .map(
                            (s) => DropdownMenuItem<int>(
                              value: s.id,
                              child: Text(s.name),
                            ),
                          )
                          .toList(),
                      validator: (v) =>
                          v == null ? 'Select a skill' : null,
                      onChanged: (value) =>
                          setState(() => _selectedSkillId = value),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            key: const ValueKey('session_date_button'),
                            onTap: _pickDate,
                            borderRadius: BorderRadius.circular(12),
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Date',
                                prefixIcon: Icon(Icons.calendar_today_rounded),
                              ),
                              child: Text(
                                SkillDateUtils.formatShortDate(_practicedAt),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            key: const ValueKey('session_time_button'),
                            onTap: _pickTime,
                            borderRadius: BorderRadius.circular(12),
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Time',
                                prefixIcon: Icon(Icons.schedule_rounded),
                              ),
                              child: Text(
                                SkillDateUtils.formatTime(_practicedAt),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const ValueKey('session_duration_field'),
                      controller: _durationController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Duration (minutes)',
                        suffixText: 'min',
                      ),
                      validator: SkillValidators.validateSessionDuration,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: _quickMinutes.map((mins) {
                        return ActionChip(
                          key: ValueKey('quick_min_$mins'),
                          label: Text('${mins}m'),
                          onPressed: () {
                            setState(() {
                              _durationController.text = mins.toString();
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    RatingSelector(
                      rating: _rating,
                      onChanged: (value) => setState(() => _rating = value),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      key: const ValueKey('session_notes_field'),
                      controller: _notesController,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Session notes (optional)',
                        hintText: 'What did you work on? Any breakthroughs?',
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const ValueKey('save_session_button'),
                        onPressed: _saving ? null : _save,
                        icon: const Icon(Icons.check_rounded),
                        label: Text(
                          _isEditing ? 'Save Session' : 'Log Session',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
