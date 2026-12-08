import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/data/database_helper.dart';
import 'package:skilllog/services/notification_adapter.dart';
import 'package:skilllog/state/skill_log_controller.dart';
import '../helpers/test_db_helper.dart';

void main() {
  group('SkillLogController skills & focus', () {
    late DatabaseHelper dbHelper;
    late FakeNotificationAdapter notifications;
    late SkillLogController controller;

    setUp(() async {
      dbHelper = await createTestDatabaseHelper();
      notifications = FakeNotificationAdapter();
      controller = SkillLogController(
        dbHelper: dbHelper,
        notificationAdapter: notifications,
        clock: () => DateTime(2026, 12, 8, 12, 0),
      );
      await controller.initialize();
    });

    tearDown(() async {
      controller.dispose();
      await dbHelper.close();
    });

    test('starts completely empty with no demo data', () {
      expect(controller.isInitialized, isTrue);
      expect(controller.skills, isEmpty);
      expect(controller.sessions, isEmpty);
      expect(controller.dashboardSummary.todayTotalMinutes, 0);
      expect(controller.globalStats.totalSessions, 0);
    });

    test('addSkill, updateSkill, setFocusSkill, and deleteSkill work cleanly', () async {
      final guitar = await controller.addSkill(
        name: 'Guitar',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
        isFocus: true,
      );
      final coding = await controller.addSkill(
        name: 'Flutter',
        category: 'Coding',
        colorValue: 0xFF14B8A6,
        iconKey: 'code',
        dailyTargetMinutes: 45,
        weeklyTargetMinutes: 200,
      );

      expect(controller.skills.length, 2);
      expect(controller.focusSkill?.id, guitar.id);

      await controller.setFocusSkill(coding.id!);
      expect(controller.focusSkill?.id, coding.id);

      await controller.updateSkill(coding.copyWith(name: 'Flutter & Dart'));
      expect(controller.skillById(coding.id!)?.name, 'Flutter & Dart');

      await controller.deleteSkill(guitar.id!);
      expect(controller.skills.length, 1);
      expect(controller.skillById(guitar.id!), isNull);
    });

    test('clearFocusSkill removes focus and trims whitespace on addSkill/updateSkill', () async {
      final created = await controller.addSkill(
        name: '  Piano  ',
        category: '  Music  ',
        colorValue: 0xFFF59E0B,
        iconKey: 'piano',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
        notes: '  Chopin  ',
        isFocus: true,
      );
      expect(created.name, 'Piano');
      expect(created.category, 'Music');
      expect(created.notes, 'Chopin');
      expect(controller.focusSkill?.id, created.id);

      await controller.clearFocusSkill();
      expect(controller.focusSkill, isNull);
      expect(controller.now, DateTime(2026, 12, 8, 12, 0));
    });

    test('deleting a skill cascades its sessions and cancels its reminder', () async {
      final skill = await controller.addSkill(
        name: 'Spanish',
        category: 'Language',
        colorValue: 0xFF14B8A6,
        iconKey: 'translate',
        dailyTargetMinutes: 20,
        weeklyTargetMinutes: 100,
        reminderEnabled: true,
      );
      await controller.logSession(
        skillId: skill.id!,
        practicedAt: DateTime(2026, 12, 8, 9, 0),
        durationMinutes: 20,
        rating: 4,
      );
      expect(controller.sessionsForSkill(skill.id!).length, 1);

      await controller.deleteSkill(skill.id!);
      expect(controller.sessions, isEmpty);
      expect(controller.sessionsForSkill(skill.id!), isEmpty);
      expect(notifications.cancelledIds, isNotEmpty);
    });
  });
}
