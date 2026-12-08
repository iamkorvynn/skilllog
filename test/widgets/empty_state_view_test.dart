import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/widgets/empty_state_view.dart';

void main() {
  group('EmptyStateView', () {
    testWidgets('renders icon, title, subtitle, and optional action button', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyStateView(
              icon: Icons.layers_rounded,
              title: 'No skills yet',
              subtitle: 'Add your first skill to begin tracking practice.',
              actionLabel: 'Add Skill',
              onAction: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.layers_rounded), findsOneWidget);
      expect(find.text('No skills yet'), findsOneWidget);
      expect(find.text('Add your first skill to begin tracking practice.'), findsOneWidget);
      expect(find.text('Add Skill'), findsOneWidget);

      await tester.tap(find.text('Add Skill'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('hides action button when actionLabel or onAction is null', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyStateView(
              icon: Icons.bar_chart_rounded,
              title: 'No stats yet',
              subtitle: 'Log a session first.',
            ),
          ),
        ),
      );

      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('hides action button when actionLabel is provided without onAction', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyStateView(
              icon: Icons.history_rounded,
              title: 'Empty',
              subtitle: 'Nothing here.',
              actionLabel: 'Add',
            ),
          ),
        ),
      );
      expect(find.byType(FilledButton), findsNothing);
    });
  });
}
