import 'package:flutter/foundation.dart';

import '../core/utils/date_utils.dart';
import '../data/database_helper.dart';
import '../data/session_repository.dart';
import '../data/settings_repository.dart';
import '../data/skill_repository.dart';
import '../models/app_settings.dart';
import '../models/practice_session.dart';
import '../models/session_filter.dart';
import '../models/skill.dart';
import '../models/stats_models.dart';
import '../services/dashboard_calculator.dart';
import '../services/notification_adapter.dart';
import '../services/reminder_service.dart';
import '../services/session_filter_service.dart';
import '../services/stats_calculator.dart';

/// Central reactive application state backed by SQLite repositories.
///
/// Streaks, goals, and statistics are recomputed from persisted sessions on every
/// load or mutation so deleted/edited sessions never leave stale cached totals.
class SkillLogController extends ChangeNotifier {
  SkillLogController({
    required DatabaseHelper dbHelper,
    NotificationAdapter? notificationAdapter,
    DateTime Function()? clock,
  }) : _skillRepo = SkillRepository(dbHelper),
       _sessionRepo = SessionRepository(dbHelper),
       _settingsRepo = SettingsRepository(dbHelper),
       _reminderService = ReminderService(
         notificationAdapter ?? FakeNotificationAdapter(),
       ),
       _clock = clock ?? DateTime.now;

  final SkillRepository _skillRepo;
  final SessionRepository _sessionRepo;
  final SettingsRepository _settingsRepo;
  final ReminderService _reminderService;
  final DateTime Function() _clock;

  List<Skill> _skills = <Skill>[];
  List<PracticeSession> _sessions = <PracticeSession>[];
  AppSettings _settings = const AppSettings();
  bool _isLoading = false;
  bool _isInitialized = false;

  List<Skill> get skills => List<Skill>.unmodifiable(_skills);
  List<PracticeSession> get sessions => List<PracticeSession>.unmodifiable(_sessions);
  AppSettings get settings => _settings;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  DateTime get now => _clock();

  Skill? skillById(int id) {
    for (final skill in _skills) {
      if (skill.id == id) return skill;
    }
    return null;
  }

  Skill? get focusSkill {
    for (final skill in _skills) {
      if (skill.isFocus) return skill;
    }
    return null;
  }

  DashboardSummary get dashboardSummary => DashboardCalculator.compute(
    skills: _skills,
    sessions: _sessions,
    weekStartDay: _settings.weekStartDay,
    now: _clock(),
  );

  GlobalStats get globalStats => StatsCalculator.computeGlobalStats(
    _skills,
    _sessions,
    weekStartDay: _settings.weekStartDay,
    now: _clock(),
  );

  SkillStats statsForSkill(Skill skill) => StatsCalculator.computeSkillStats(
    skill,
    _sessions,
    weekStartDay: _settings.weekStartDay,
    now: _clock(),
  );

  List<PracticeSession> sessionsForSkill(int skillId) {
    return _sessions.where((s) => s.skillId == skillId).toList();
  }

  List<PracticeSession> filterSessions(SessionFilter filter) {
    return SessionFilterService.apply(
      _sessions,
      filter,
      weekStartDay: _settings.weekStartDay,
      now: _clock(),
    );
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _reminderService.initialize();
      await _reloadAll();
      _isInitialized = true;
      await _syncRemindersSafe();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _reloadAll() async {
    _skills = await _skillRepo.getAllSkills();
    _sessions = await _sessionRepo.getAllSessions();
    _settings = await _settingsRepo.loadSettings();
  }

  Future<void> _syncRemindersSafe() async {
    try {
      await _reminderService.syncReminders(
        settings: _settings,
        skills: _skills,
        sessions: _sessions,
      );
    } catch (_) {
      // Never block local tracking if platform notifications fail in host env.
    }
  }

  Future<Skill> addSkill({
    required String name,
    required String category,
    required int colorValue,
    required String iconKey,
    required int dailyTargetMinutes,
    required int weeklyTargetMinutes,
    String notes = '',
    bool isFocus = false,
    bool reminderEnabled = false,
    int? reminderHour,
    int? reminderMinute,
  }) async {
    final nowMs = SkillDateUtils.toUtcMillis(_clock());
    final created = await _skillRepo.createSkill(
      Skill(
        name: name.trim(),
        category: category.trim(),
        colorValue: colorValue,
        iconKey: iconKey,
        dailyTargetMinutes: dailyTargetMinutes,
        weeklyTargetMinutes: weeklyTargetMinutes,
        notes: notes.trim(),
        isFocus: isFocus,
        reminderEnabled: reminderEnabled,
        reminderHour: reminderHour,
        reminderMinute: reminderMinute,
        createdAtMs: nowMs,
        updatedAtMs: nowMs,
      ),
    );
    await _reloadAll();
    notifyListeners();
    await _syncRemindersSafe();
    return created;
  }

  Future<Skill> updateSkill(Skill skill) async {
    final nowMs = SkillDateUtils.toUtcMillis(_clock());
    final updated = await _skillRepo.updateSkill(
      skill.copyWith(
        name: skill.name.trim(),
        category: skill.category.trim(),
        notes: skill.notes.trim(),
        updatedAtMs: nowMs,
      ),
    );
    await _reloadAll();
    notifyListeners();
    await _syncRemindersSafe();
    return updated;
  }

  Future<void> deleteSkill(int skillId) async {
    await _skillRepo.deleteSkill(skillId);
    await _reminderService.cancelSkillReminder(skillId);
    await _reloadAll();
    notifyListeners();
    await _syncRemindersSafe();
  }

  Future<void> setFocusSkill(int skillId) async {
    await _skillRepo.setFocusSkill(skillId);
    await _reloadAll();
    notifyListeners();
  }

  Future<void> clearFocusSkill() async {
    await _skillRepo.clearFocusSkill();
    await _reloadAll();
    notifyListeners();
  }

  Future<PracticeSession> logSession({
    required int skillId,
    required DateTime practicedAt,
    required int durationMinutes,
    String notes = '',
    required int rating,
    SessionSource source = SessionSource.manual,
  }) async {
    final nowMs = SkillDateUtils.toUtcMillis(_clock());
    final created = await _sessionRepo.createSession(
      PracticeSession(
        skillId: skillId,
        practicedAtMs: SkillDateUtils.toUtcMillis(practicedAt),
        durationMinutes: durationMinutes,
        notes: notes.trim(),
        rating: rating,
        source: source,
        createdAtMs: nowMs,
      ),
    );
    await _reloadAll();
    notifyListeners();
    await _syncRemindersSafe();
    return created;
  }

  Future<PracticeSession> updateSession(PracticeSession session) async {
    final updated = await _sessionRepo.updateSession(
      session.copyWith(notes: session.notes.trim()),
    );
    await _reloadAll();
    notifyListeners();
    await _syncRemindersSafe();
    return updated;
  }

  Future<void> deleteSession(int sessionId) async {
    await _sessionRepo.deleteSession(sessionId);
    await _reloadAll();
    notifyListeners();
    await _syncRemindersSafe();
  }

  Future<void> updateSettings(AppSettings updated) async {
    if (updated.globalReminderEnabled && !_settings.globalReminderEnabled) {
      await _reminderService.requestPermissions();
    }
    await _settingsRepo.saveSettings(updated);
    await _reloadAll();
    notifyListeners();
    await _syncRemindersSafe();
  }

  Future<void> clearAllData() async {
    await _settingsRepo.clearAllData();
    await _reminderService.cancelAll();
    await _reloadAll();
    notifyListeners();
  }
}
