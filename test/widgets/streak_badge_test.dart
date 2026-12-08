import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/widgets/streak_badge.dart';

void main() {
  group('StreakBadge', () {
    testWidgets('renders singular and plural day labels', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                StreakBadge(days: 0),
                StreakBadge(days: 1),
                StreakBadge(days: 5, label: 'streak'),
                StreakBadge(days: 12, compact: true),
              ],
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.local_fire_department_rounded), findsNWidgets(4));
      expect(find.text('0 days'), findsOneWidget);
      expect(find.text('1 day'), findsOneWidget);
      expect(find.text('5 days streak'), findsOneWidget);
      expect(find.text('12d'), findsOneWidget);
    });

    testWidgets('renders compact badge with optional label and zero days', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                StreakBadge(days: 0, compact: true),
                StreakBadge(days: 1, label: 'best'),
              ],
            ),
          ),
        ),
      );

      expect(find.text('0d'), findsOneWidget);
      expect(find.text('1 day best'), findsOneWidget);
    });
  });
}
