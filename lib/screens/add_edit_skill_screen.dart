import 'package:material_ui/material_ui.dart';

import '../core/constants/skill_presets.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/duration_formatter.dart';
import '../core/utils/validators.dart';
import '../models/skill.dart';
import '../state/skill_log_controller.dart';
import '../widgets/color_picker_row.dart';
import '../widgets/icon_picker_grid.dart';

/// Form screen to create or edit a tracked [Skill].
///
/// Uses [SingleChildScrollView] + [Column] so off-screen form fields always
/// remain mounted and participate in validation on save.
class AddEditSkillScreen extends StatefulWidget {
  const AddEditSkillScreen({
    super.key,
    required this.controller,
    this.existingSkill,
  });

  final SkillLogController controller;
  final Skill? existingSkill;

  @override
  State<AddEditSkillScreen> createState() => _AddEditSkillScreenState();
}

class _AddEditSkillScreenState extends State<AddEditSkillScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _customCategoryController;
  late final TextEditingController _dailyTargetController;
  late final TextEditingController _weeklyTargetController;
  late final TextEditingController _notesController;

  late String _selectedCategory;
  late bool _isCustomCategory;
  late int _selectedColorValue;
  late String _selectedIconKey;
  late bool _isFocus;
  late bool _reminderEnabled;
  TimeOfDay? _customReminderTime;
  bool _saving = false;

  bool get _isEditing => widget.existingSkill != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingSkill;
    _nameController = TextEditingController(text: existing?.name ?? '');

    final initialCategory = existing?.category ?? SkillPresets.categories.first;
    final isPreset = SkillPresets.categories.contains(initialCategory);
    _isCustomCategory = !isPreset;
    _selectedCategory = isPreset ? initialCategory : 'Custom';
    _customCategoryController = TextEditingController(
      text: isPreset ? '' : initialCategory,
    );

    _dailyTargetController = TextEditingController(
      text: (existing?.dailyTargetMinutes ?? 30).toString(),
    );
    _weeklyTargetController = TextEditingController(
      text: (existing?.weeklyTargetMinutes ?? 150).toString(),
    );
    _notesController = TextEditingController(text: existing?.notes ?? '');

    _selectedColorValue =
        existing?.colorValue ?? AppColors.skillPalette.first.toARGB32();
    _selectedIconKey = existing?.iconKey ?? SkillPresets.icons.first.key;
    _isFocus = existing?.isFocus ?? false;
    _reminderEnabled = existing?.reminderEnabled ?? false;
    if (existing?.reminderHour != null && existing?.reminderMinute != null) {
      _customReminderTime = TimeOfDay(
        hour: existing!.reminderHour!,
        minute: existing.reminderMinute!,
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _customCategoryController.dispose();
    _dailyTargetController.dispose();
    _weeklyTargetController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickReminderTime() async {
    final global = widget.controller.settings;
    final initial = _customReminderTime ??
        TimeOfDay(
          hour: global.globalReminderHour,
          minute: global.globalReminderMinute,
        );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null && mounted) {
      setState(() => _customReminderTime = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);

    final category = _isCustomCategory
        ? _customCategoryController.text.trim()
        : _selectedCategory;
    final daily = int.parse(_dailyTargetController.text.trim());
    final weekly = int.parse(_weeklyTargetController.text.trim());

    try {
      if (_isEditing) {
        final updated = widget.existingSkill!.copyWith(
          name: _nameController.text.trim(),
          category: category,
          colorValue: _selectedColorValue,
          iconKey: _selectedIconKey,
          dailyTargetMinutes: daily,
          weeklyTargetMinutes: weekly,
          notes: _notesController.text.trim(),
          isFocus: _isFocus,
          reminderEnabled: _reminderEnabled,
          reminderHour: _customReminderTime?.hour,
          reminderMinute: _customReminderTime?.minute,
          clearReminderTime: _customReminderTime == null,
        );
        await widget.controller.updateSkill(updated);
      } else {
        await widget.controller.addSkill(
          name: _nameController.text.trim(),
          category: category,
          colorValue: _selectedColorValue,
          iconKey: _selectedIconKey,
          dailyTargetMinutes: daily,
          weeklyTargetMinutes: weekly,
          notes: _notesController.text.trim(),
          isFocus: _isFocus,
          reminderEnabled: _reminderEnabled,
          reminderHour: _customReminderTime?.hour,
          reminderMinute: _customReminderTime?.minute,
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = Color(_selectedColorValue);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Skill' : 'Add Skill'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              key: const ValueKey('save_skill_button'),
              onPressed: _saving ? null : _save,
              child: Text(_isEditing ? 'Save' : 'Create'),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                key: const ValueKey('skill_name_field'),
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Skill name',
                  hintText: 'e.g. Acoustic Guitar, Rust, Spanish',
                ),
                validator: SkillValidators.validateSkillName,
              ),
              const SizedBox(height: 20),
              Text(
                'Category',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ...SkillPresets.categories.map((cat) {
                    final selected = !_isCustomCategory && _selectedCategory == cat;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      onSelected: (_) {
                        setState(() {
                          _isCustomCategory = false;
                          _selectedCategory = cat;
                        });
                      },
                    );
                  }),
                  ChoiceChip(
                    key: const ValueKey('custom_category_chip'),
                    label: const Text('Custom'),
                    selected: _isCustomCategory,
                    onSelected: (_) {
                      setState(() {
                        _isCustomCategory = true;
                        _selectedCategory = 'Custom';
                      });
                    },
                  ),
                ],
              ),
              if (_isCustomCategory) ...[
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('custom_category_field'),
                  controller: _customCategoryController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Custom category',
                    hintText: 'e.g. Woodworking, Chess, Calligraphy',
                  ),
                  validator: SkillValidators.validateCategory,
                ),
              ],
              const SizedBox(height: 20),
              Text(
                'Accent color',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              ColorPickerRow(
                selectedColorValue: _selectedColorValue,
                onSelected: (value) =>
                    setState(() => _selectedColorValue = value),
              ),
              const SizedBox(height: 20),
              Text(
                'Icon',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              IconPickerGrid(
                selectedIconKey: _selectedIconKey,
                accentColor: accent,
                onSelected: (key) => setState(() => _selectedIconKey = key),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const ValueKey('daily_target_field'),
                      controller: _dailyTargetController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Daily target (min)',
                        suffixText: 'min',
                      ),
                      validator: (v) => SkillValidators.validateTargetMinutes(
                        v,
                        label: 'Daily',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      key: const ValueKey('weekly_target_field'),
                      controller: _weeklyTargetController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Weekly target (min)',
                        suffixText: 'min',
                      ),
                      validator: (v) => SkillValidators.validateTargetMinutes(
                        v,
                        label: 'Weekly',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('skill_notes_field'),
                controller: _notesController,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Focus areas, exercises, or resources',
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      key: const ValueKey('focus_skill_switch'),
                      title: const Text('Current focus skill'),
                      subtitle: const Text(
                        'Highlight this skill on your Dashboard',
                      ),
                      value: _isFocus,
                      onChanged: (v) => setState(() => _isFocus = v),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      key: const ValueKey('skill_reminder_switch'),
                      title: const Text('Daily practice reminder'),
                      subtitle: const Text(
                        'Nudge when no session is logged today',
                      ),
                      value: _reminderEnabled,
                      onChanged: (v) => setState(() => _reminderEnabled = v),
                    ),
                    if (_reminderEnabled) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.notifications_active_outlined),
                        title: const Text('Reminder time'),
                        subtitle: Text(
                          _customReminderTime != null
                              ? DurationFormatter.formatTimeOfDay(
                                  _customReminderTime!.hour,
                                  _customReminderTime!.minute,
                                )
                              : 'Using global (${DurationFormatter.formatTimeOfDay(widget.controller.settings.globalReminderHour, widget.controller.settings.globalReminderMinute)})',
                        ),
                        trailing: _customReminderTime != null
                            ? IconButton(
                                tooltip: 'Use global time',
                                onPressed: () =>
                                    setState(() => _customReminderTime = null),
                                icon: const Icon(Icons.clear_rounded),
                              )
                            : const Icon(Icons.chevron_right_rounded),
                        onTap: _pickReminderTime,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const ValueKey('submit_skill_button'),
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(_isEditing ? 'Save Changes' : 'Create Skill'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
