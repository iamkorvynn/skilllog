import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/widgets/confirm_dialog.dart';

void main() {
  group('showConfirmDialog', () {
    testWidgets('returns true when confirmed and false when cancelled', (tester) async {
      bool? lastResult;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  lastResult = await showConfirmDialog(
                    context,
                    title: 'Clear Data?',
                    message: 'This deletes everything.',
                    confirmLabel: 'Delete',
                    destructive: true,
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Clear Data?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      expect(lastResult, isFalse);

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text('Delete'));
      await tester.pump();
      expect(lastResult, isTrue);
    });

    testWidgets('supports non-destructive mode with default Confirm label', (tester) async {
      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await showConfirmDialog(
                    context,
                    title: 'Reset?',
                    message: 'Reset filters.',
                  );
                },
                child: const Text('Ask'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Ask'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Confirm'), findsOneWidget);
      await tester.tap(find.text('Confirm'));
      await tester.pump();
      expect(result, isTrue);
    });
  });
}
