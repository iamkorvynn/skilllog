import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/widgets/rating_selector.dart';

void main() {
  group('RatingSelector & RatingBadge', () {
    testWidgets('RatingSelector updates rating when star button tapped', (tester) async {
      var selected = 3;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return RatingSelector(
                  rating: selected,
                  onChanged: (value) => setState(() => selected = value),
                );
              },
            ),
          ),
        ),
      );

      expect(find.text('3/5 · Steady'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('rating_star_5')));
      await tester.pump();
      expect(selected, 5);
      expect(find.text('5/5 · Flow'), findsOneWidget);
    });

    testWidgets('RatingBadge displays compact rating score', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: RatingBadge(rating: 4)),
        ),
      );

      expect(find.text('4/5'), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    });

    testWidgets('RatingSelector displays all 5 intensity labels', (tester) async {
      var rating = 1;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => RatingSelector(
                rating: rating,
                onChanged: (v) => setState(() => rating = v),
              ),
            ),
          ),
        ),
      );

      expect(find.text('1/5 · Rough'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('rating_star_2')));
      await tester.pump();
      expect(find.text('2/5 · Slow'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('rating_star_4')));
      await tester.pump();
      expect(find.text('4/5 · Focused'), findsOneWidget);
    });
  });
}
