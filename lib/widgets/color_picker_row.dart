import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

/// Selectable swatch grid for picking a skill accent color.
class ColorPickerRow extends StatelessWidget {
  const ColorPickerRow({
    super.key,
    required this.selectedColorValue,
    required this.onSelected,
  });

  final int selectedColorValue;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: AppColors.skillPalette.map((color) {
        final value = color.toARGB32();
        final isSelected = value == selectedColorValue;
        return InkWell(
          key: ValueKey('color_swatch_$value'),
          onTap: () => onSelected(value),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected
                    ? Theme.of(context).colorScheme.onSurface
                    : Colors.transparent,
                width: 2.5,
              ),
            ),
            child: isSelected
                ? Icon(
                    Icons.check_rounded,
                    size: 20,
                    color: AppColors.contrastOn(color),
                  )
                : null,
          ),
        );
      }).toList(),
    );
  }
}
