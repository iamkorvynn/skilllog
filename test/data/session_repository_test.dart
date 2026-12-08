import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/core/utils/date_utils.dart';
import 'package:skilllog/data/database_helper.dart';
import 'package:skilllog/data/session_repository.dart';
import 'package:skilllog/data/skill_repository.dart';
import 'package:skilllog/models/practice_session.dart';
import 'package:skilllog/models/skill.dart';
import '../helpers/test_db_helper.dart';

void main() {
  group('SessionRepository', () {
    late DatabaseHelper dbHelper;
    late SkillRepository skillRepo;
    late SessionRepository sessionRepo;
    late Skill skill;

    setUp(() async {
      dbHelper = await createTestDatabaseHelper();
      skillRepo = SkillRepository(dbHelper);
      sessionRepo = SessionRepository(dbHelper);
      skill = await skillRepo.createSkill(
        const Skill(
          name: 'Guitar',
          category: 'Music',
          colorValue: 0xFFF59E0B,
          iconKey: 'music_note',
          dailyTargetMinutes: 30,
          weeklyTargetMinutes: 150,
          createdAtMs: 1700000000000,
          updatedAtMs: 1700000000000,
        ),
      );
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('createSession persists valid session and assigns id', () async {
      final ms = SkillDateUtils.toUtcMillis(DateTime(2026, 12, 8, 10, 0));
      final created = await sessionRepo.createSession(
        PracticeSession(
          skillId: skill.id!,
          practicedAtMs: ms,
          durationMinutes: 30,
          notes: 'Scales',
          rating: 5,
          source: SessionSource.manual,
          createdAtMs: ms,
        ),
      );

      expect(created.id, isNotNull);
      final loaded = await sessionRepo.getSessionById(created.id!);
      expect(loaded, created);
      expect(
        await sessionRepo.hasSessionOnLocalDay(
          skill.id!,
          DateTime(2026, 12, 8),
        ),
        isTrue,
      );
      expect(
        await sessionRepo.hasSessionOnLocalDay(
          skill.id!,
          DateTime(2026, 12, 7),
        ),
        isFalse,
      );
    });

    test('updateSession and deleteSession modify stored sessions', () async {
      final ms = SkillDateUtils.toUtcMillis(DateTime(2026, 12, 8, 10, 0));
      final created = await sessionRepo.createSession(
        PracticeSession(
          skillId: skill.id!,
          practicedAtMs: ms,
          durationMinutes: 20,
          notes: 'Initial',
          rating: 3,
          createdAtMs: ms,
        ),
      );

      final updated = await sessionRepo.updateSession(
        created.copyWith(durationMinutes: 45, notes: 'Deep focus', rating: 5),
      );
      expect(
        (await sessionRepo.getSessionById(created.id!))?.durationMinutes,
        45,
      );
      expect(updated.notes, 'Deep focus');

      await sessionRepo.deleteSession(created.id!);
      expect(await sessionRepo.getSessionById(created.id!), isNull);
      expect(await sessionRepo.getAllSessions(), isEmpty);
    });

    test('createSession rejects foreign key violation for nonexistent skill', () async {
      final ms = SkillDateUtils.toUtcMillis(DateTime(2026, 12, 8, 10, 0));
      await expectLater(
        () => sessionRepo.createSession(
          PracticeSession(
            skillId: 9999,
            practicedAtMs: ms,
            durationMinutes: 15,
            rating: 4,
            createdAtMs: ms,
          ),
        ),
        throwsException,
      );
    });

    test('getSessionsForSkill filters by skill and orders newest first', () async {
      final other = await skillRepo.createSkill(
        const Skill(
          name: 'Coding',
          category: 'Coding',
          colorValue: 0xFF14B8A6,
          iconKey: 'code',
          dailyTargetMinutes: 30,
          weeklyTargetMinutes: 150,
          createdAtMs: 1700000000000,
          updatedAtMs: 1700000000000,
        ),
      );
      final t1 = SkillDateUtils.toUtcMillis(DateTime(2026, 12, 7, 10, 0));
      final t2 = SkillDateUtils.toUtcMillis(DateTime(2026, 12, 8, 10, 0));
      await sessionRepo.createSession(
        PracticeSession(
          skillId: skill.id!,
          practicedAtMs: t1,
          durationMinutes: 15,
          rating: 4,
          createdAtMs: t1,
        ),
      );
      await sessionRepo.createSession(
        PracticeSession(
          skillId: skill.id!,
          practicedAtMs: t2,
          durationMinutes: 25,
          rating: 5,
          createdAtMs: t2,
        ),
      );
      await sessionRepo.createSession(
        PracticeSession(
          skillId: other.id!,
          practicedAtMs: t2,
          durationMinutes: 40,
          rating: 4,
          createdAtMs: t2,
        ),
      );

      final guitarSessions = await sessionRepo.getSessionsForSkill(skill.id!);
      expect(guitarSessions.length, 2);
      expect(guitarSessions.first.durationMinutes, 25);
      expect(guitarSessions.last.durationMinutes, 15);
    });

    test('updateSession rejects missing id', () async {
      final ms = SkillDateUtils.toUtcMillis(DateTime(2026, 12, 8, 10, 0));
      await expectLater(
        () => sessionRepo.updateSession(
          PracticeSession(
            skillId: skill.id!,
            practicedAtMs: ms,
            durationMinutes: 20,
            rating: 4,
            createdAtMs: ms,
          ),
        ),
        throwsArgumentError,
      );
    });
  });
}
