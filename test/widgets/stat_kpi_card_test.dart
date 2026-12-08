import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/widgets/stat_kpi_card.dart';

void main() {
  group('StatKpiCard', () {
    testWidgets('displays label, value, icon, and optional subtitle', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatKpiCard(
              label: 'Total Practice',
              value: '3h 20m',
              icon: Icons.schedule_rounded,
              subtitle: '8 sessions',
            ),
          ),
        ),
      );

      expect(find.text('Total Practice'), findsOneWidget);
      expect(find.text('3h 20m'), findsOneWidget);
      expect(find.text('8 sessions'), findsOneWidget);
      expect(find.byIcon(Icons.schedule_rounded), findsOneWidget);
    });

    testWidgets('renders cleanly without optional subtitle', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatKpiCard(
              label: 'Longest Streak',
              value: '9d',
              icon: Icons.local_fire_department_rounded,
            ),
          ),
        ),
      );

      expect(find.text('Longest Streak'), findsOneWidget);
      expect(find.text('9d'), findsOneWidget);
    });
  });
}
