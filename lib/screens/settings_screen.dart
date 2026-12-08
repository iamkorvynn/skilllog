import 'package:material_ui/material_ui.dart';

import '../core/utils/date_utils.dart';
import '../core/utils/duration_formatter.dart';
import '../models/skill.dart';
import '../state/skill_log_controller.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/skill_icon_avatar.dart';

/// Application settings: reminders, week start day, theme, and full data wipe.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
  });

  final SkillLogController controller;

  Future<void> _pickGlobalReminderTime(BuildContext context) async {
    final s = controller.settings;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: s.globalReminderHour,
        minute: s.globalReminderMinute,
      ),
    );
    if (picked == null) return;
    await controller.updateSettings(
      s.copyWith(
        globalReminderHour: picked.hour,
        globalReminderMinute: picked.minute,
      ),
    );
  }

  Future<void> _toggleSkillReminder(Skill skill, bool enabled) async {
    await controller.updateSkill(skill.copyWith(reminderEnabled: enabled));
  }

  Future<void> _pickSkillReminderTime(BuildContext context, Skill skill) async {
    final s = controller.settings;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: skill.reminderHour ?? s.globalReminderHour,
        minute: skill.reminderMinute ?? s.globalReminderMinute,
      ),
    );
    if (picked == null) return;
    await controller.updateSkill(
      skill.copyWith(
        reminderEnabled: true,
        reminderHour: picked.hour,
        reminderMinute: picked.minute,
      ),
    );
  }

  Future<void> _clearSkillReminderTime(Skill skill) async {
    await controller.updateSkill(skill.copyWith(clearReminderTime: true));
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Clear all data?',
      message:
          'This permanently deletes all skills, practice sessions, streaks, and resets settings.',
      confirmLabel: 'Clear Everything',
      destructive: true,
    );
    if (!confirmed) return;
    await controller.clearAllData();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All SkillLog data cleared')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final settings = controller.settings;
        final skills = controller.skills;
        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reminders',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        key: const ValueKey('settings_global_reminder_switch'),
                        title: const Text('Daily practice reminders'),
                        subtitle: const Text(
                          'Nudge when skills have no sessions logged today',
                        ),
                        value: settings.globalReminderEnabled,
                        onChanged: (enabled) => controller.updateSettings(
                          settings.copyWith(globalReminderEnabled: enabled),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        key: const ValueKey('settings_reminder_time_tile'),
                        leading: const Icon(Icons.notifications_outlined),
                        title: const Text('Default reminder time'),
                        subtitle: Text(
                          DurationFormatter.formatTimeOfDay(
                            settings.globalReminderHour,
                            settings.globalReminderMinute,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _pickGlobalReminderTime(context),
                      ),
                    ],
                  ),
                ),

                if (skills.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Per-Skill Reminders',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: List<Widget>.generate(skills.length, (i) {
                        final skill = skills[i];
                        final timeStr = skill.hasCustomReminderTime
                            ? DurationFormatter.formatTimeOfDay(
                                skill.reminderHour!,
                                skill.reminderMinute!,
                              )
                            : 'Global (${DurationFormatter.formatTimeOfDay(settings.globalReminderHour, settings.globalReminderMinute)})';

                        return Column(
                          children: [
                            if (i > 0) const Divider(height: 1),
                            ListTile(
                              leading: SkillIconAvatar(
                                iconKey: skill.iconKey,
                                color: skill.color,
                                size: 36,
                              ),
                              title: Text(skill.name),
                              subtitle: Text(timeStr),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (skill.hasCustomReminderTime)
                                    IconButton(
                                      key: ValueKey(
                                        'skill_reminder_clear_${skill.id}',
                                      ),
                                      tooltip: 'Use default time',
                                      onPressed: () =>
                                          _clearSkillReminderTime(skill),
                                      icon: const Icon(Icons.close_rounded, size: 18),
                                    ),
                                  IconButton(
                                    key: ValueKey(
                                      'skill_reminder_time_${skill.id}',
                                    ),
                                    tooltip: 'Set reminder time',
                                    onPressed: () =>
                                        _pickSkillReminderTime(context, skill),
                                    icon: const Icon(Icons.schedule_rounded, size: 20),
                                  ),
                                  Switch(
                                    key: ValueKey(
                                      'skill_reminder_toggle_${skill.id}',
                                    ),
                                    value: skill.reminderEnabled,
                                    onChanged: (v) =>
                                        _toggleSkillReminder(skill, v),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ],

                const SizedBox(height: 20),
                Text(
                  'Preferences',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DropdownButtonFormField<int>(
                          key: const ValueKey('settings_week_start_dropdown'),
                          initialValue: settings.weekStartDay,
                          decoration: const InputDecoration(
                            labelText: 'Week starts on',
                            prefixIcon: Icon(Icons.calendar_view_week_rounded),
                          ),
                          items: List<int>.generate(7, (i) => i + 1)
                              .map(
                                (day) => DropdownMenuItem<int>(
                                  value: day,
                                  child: Text(SkillDateUtils.weekdayName(day)),
                                ),
                              )
                              .toList(),
                          onChanged: (day) {
                            if (day != null) {
                              controller.updateSettings(
                                settings.copyWith(weekStartDay: day),
                              );
                            }
                          },
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<ThemeMode>(
                          key: const ValueKey('settings_theme_dropdown'),
                          initialValue: settings.themeMode,
                          decoration: const InputDecoration(
                            labelText: 'Appearance',
                            prefixIcon: Icon(Icons.palette_outlined),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: ThemeMode.dark,
                              child: Text('Dark (Practice Room)'),
                            ),
                            DropdownMenuItem(
                              value: ThemeMode.light,
                              child: Text('Light (Studio Paper)'),
                            ),
                            DropdownMenuItem(
                              value: ThemeMode.system,
                              child: Text('System Default'),
                            ),
                          ],
                          onChanged: (mode) {
                            if (mode != null) {
                              controller.updateSettings(
                                settings.copyWith(themeMode: mode),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),
                Text(
                  'Data',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    key: const ValueKey('settings_clear_all_button'),
                    leading: Icon(
                      Icons.delete_forever_rounded,
                      color: colors.error,
                    ),
                    title: Text(
                      'Clear all data',
                      style: TextStyle(
                        color: colors.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: const Text(
                      'Delete all skills, sessions, and reset preferences',
                    ),
                    onTap: () => _confirmClearAll(context),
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
