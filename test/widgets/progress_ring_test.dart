import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/widgets/progress_ring.dart';

void main() {
  group('ProgressRing', () {
    testWidgets('renders CustomPaint and centered child', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ProgressRing(
              progress: 0.75,
              color: Colors.amber,
              size: 80,
              child: Text('75%'),
            ),
          ),
        ),
      );

      expect(find.text('75%'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
      final box = tester.getSize(find.byType(ProgressRing));
      expect(box, const Size(80, 80));
    });
  });
}
