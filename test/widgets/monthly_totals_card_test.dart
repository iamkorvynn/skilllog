import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/models/stats_models.dart';
import 'package:skilllog/widgets/monthly_totals_card.dart';

void main() {
  group('MonthlyTotalsCard', () {
    testWidgets('renders monthly practice totals and session counts', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MonthlyTotalsCard(
              months: [
                MonthlyTotal(
                  year: 2026,
                  month: 12,
                  totalMinutes: 150,
                  sessionCount: 4,
                ),
                MonthlyTotal(
                  year: 2026,
                  month: 11,
                  totalMinutes: 45,
                  sessionCount: 1,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Monthly Totals'), findsOneWidget);
      expect(find.text('Dec 2026'), findsOneWidget);
      expect(find.text('2h 30m'), findsOneWidget);
      expect(find.text('4 sessions'), findsOneWidget);
      expect(find.text('Nov 2026'), findsOneWidget);
      expect(find.text('1 session'), findsOneWidget);
    });

    testWidgets('shows empty copy when months list is empty', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: MonthlyTotalsCard(months: [])),
        ),
      );

      expect(find.text('Monthly Totals'), findsOneWidget);
      expect(find.text('No monthly totals yet.'), findsOneWidget);
    });
  });
}
