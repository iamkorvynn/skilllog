import 'package:material_ui/material_ui.dart';

import '../core/constants/skill_presets.dart';

/// Selectable grid of curated skill icons.
class IconPickerGrid extends StatelessWidget {
  const IconPickerGrid({
    super.key,
    required this.selectedIconKey,
    required this.accentColor,
    required this.onSelected,
  });

  final String selectedIconKey;
  final Color accentColor;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: SkillPresets.icons.map((option) {
        final selected = option.key == selectedIconKey;
        return InkWell(
          key: ValueKey('icon_choice_${option.key}'),
          onTap: () => onSelected(option.key),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: selected
                  ? accentColor.withValues(alpha: 0.2)
                  : theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? accentColor : theme.colorScheme.outline,
                width: selected ? 1.8 : 1.0,
              ),
            ),
            child: Icon(
              option.icon,
              color: selected
                  ? accentColor
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        );
      }).toList(),
    );
  }
}
