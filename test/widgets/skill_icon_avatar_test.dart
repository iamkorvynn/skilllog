import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/widgets/skill_icon_avatar.dart';

void main() {
  group('SkillIconAvatar', () {
    testWidgets('renders icon matching iconKey at specified size', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SkillIconAvatar(
              iconKey: 'code',
              color: Colors.teal,
              size: 52,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.code_rounded), findsOneWidget);
      expect(tester.getSize(find.byType(SkillIconAvatar)), const Size(52, 52));
    });

    testWidgets('falls back to star icon for unknown iconKey', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SkillIconAvatar(
              iconKey: 'nonexistent',
              color: Colors.amber,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    });
  });
}
