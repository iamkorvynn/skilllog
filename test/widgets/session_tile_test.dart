import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/core/utils/date_utils.dart';
import 'package:skilllog/models/practice_session.dart';
import 'package:skilllog/models/skill.dart';
import 'package:skilllog/widgets/session_tile.dart';

void main() {
  const skill = Skill(
    id: 1,
    name: 'Guitar',
    category: 'Music',
    colorValue: 0xFFF59E0B,
    iconKey: 'music_note',
    dailyTargetMinutes: 30,
    weeklyTargetMinutes: 150,
    createdAtMs: 1700000000000,
    updatedAtMs: 1700000000000,
  );

  final session = PracticeSession(
    id: 5,
    skillId: 1,
    practicedAtMs: SkillDateUtils.toUtcMillis(DateTime(2026, 12, 8, 10, 30)),
    durationMinutes: 45,
    notes: 'Practiced pentatonic runs',
    rating: 5,
    source: SessionSource.timer,
    createdAtMs: 1700000000000,
  );

  group('SessionTile', () {
    testWidgets('displays skill name, duration, rating, timer tag, notes, and callbacks', (tester) async {
      var edited = false;
      var deleted = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SessionTile(
              session: session,
              skill: skill,
              onEdit: () => edited = true,
              onDelete: () => deleted = true,
            ),
          ),
        ),
      );

      expect(find.text('Guitar'), findsOneWidget);
      expect(find.text('45m'), findsOneWidget);
      expect(find.text('5/5'), findsOneWidget);
      expect(find.text('Timer'), findsOneWidget);
      expect(find.text('Practiced pentatonic runs'), findsOneWidget);

      await tester.tap(find.byTooltip('Edit session'));
      await tester.pump();
      expect(edited, isTrue);

      await tester.tap(find.byTooltip('Delete session'));
      await tester.pump();
      expect(deleted, isTrue);
    });

    testWidgets('hides Timer tag, notes, and action buttons for manual read-only session', (tester) async {
      final manualSession = PracticeSession(
        id: 6,
        skillId: 1,
        practicedAtMs: SkillDateUtils.toUtcMillis(DateTime(2026, 12, 8, 8, 0)),
        durationMinutes: 20,
        notes: '   ',
        rating: 3,
        source: SessionSource.manual,
        createdAtMs: 1700000000000,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SessionTile(session: manualSession),
          ),
        ),
      );

      expect(find.text('Practice Session'), findsOneWidget);
      expect(find.text('20m'), findsOneWidget);
      expect(find.text('Timer'), findsNothing);
      expect(find.byTooltip('Edit session'), findsNothing);
      expect(find.byTooltip('Delete session'), findsNothing);
    });
  });
}
