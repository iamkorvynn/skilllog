import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/core/theme/app_colors.dart';
import 'package:skilllog/widgets/color_picker_row.dart';
import 'package:skilllog/widgets/icon_picker_grid.dart';

void main() {
  group('ColorPickerRow & IconPickerGrid', () {
    testWidgets('ColorPickerRow selects tapped swatch', (tester) async {
      var selected = AppColors.skillPalette.first.toARGB32();
      final target = AppColors.skillPalette[2].toARGB32();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return ColorPickerRow(
                  selectedColorValue: selected,
                  onSelected: (v) => setState(() => selected = v),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(ValueKey('color_swatch_$target')));
      await tester.pump();
      expect(selected, target);
    });

    testWidgets('IconPickerGrid selects tapped icon', (tester) async {
      var selected = 'music_note';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return IconPickerGrid(
                  selectedIconKey: selected,
                  accentColor: AppColors.amber,
                  onSelected: (v) => setState(() => selected = v),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('icon_choice_code')));
      await tester.pump();
      expect(selected, 'code');
    });

    testWidgets('ColorPickerRow renders all 10 palette swatches', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ColorPickerRow(
              selectedColorValue: AppColors.skillPalette.first.toARGB32(),
              onSelected: (_) {},
            ),
          ),
        ),
      );

      for (final color in AppColors.skillPalette) {
        expect(
          find.byKey(ValueKey('color_swatch_${color.toARGB32()}')),
          findsOneWidget,
        );
      }
    });
  });
}
