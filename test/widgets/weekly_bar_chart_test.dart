import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/models/stats_models.dart';
import 'package:skilllog/widgets/weekly_bar_chart.dart';

void main() {
  group('WeeklyBarChart', () {
    testWidgets('renders 8 weekly bars and formatted totals', (tester) async {
      final weeks = List<WeeklyTotal>.generate(
        8,
        (i) => WeeklyTotal(
          weekStartLocal: DateTime(2026, 10, 19).add(Duration(days: i * 7)),
          totalMinutes: i == 7 ? 90 : (i * 10),
          sessionCount: i,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: WeeklyBarChart(weeks: weeks)),
        ),
      );

      expect(find.text('Last 8 Weeks'), findsOneWidget);
      expect(find.text('1h 30m'), findsOneWidget);
      expect(find.text('7 Dec'), findsOneWidget);
    });

    testWidgets('renders zeroed bars safely when all weeks have 0 minutes', (tester) async {
      final emptyWeeks = List<WeeklyTotal>.generate(
        8,
        (i) => WeeklyTotal(
          weekStartLocal: DateTime(2026, 10, 19).add(Duration(days: i * 7)),
          totalMinutes: 0,
          sessionCount: 0,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: WeeklyBarChart(weeks: emptyWeeks)),
        ),
      );

      expect(find.text('Last 8 Weeks'), findsOneWidget);
      expect(find.text('0'), findsNWidgets(8));
    });
  });
}
