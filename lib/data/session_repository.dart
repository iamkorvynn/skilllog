import '../core/utils/date_utils.dart';
import '../models/practice_session.dart';
import 'database_helper.dart';

/// SQLite repository for [PracticeSession] persistence and validation.
class SessionRepository {
  SessionRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  void _validateSession(PracticeSession session) {
    if (session.durationMinutes <= 0) {
      throw ArgumentError('Session duration must be greater than 0 minutes');
    }
    if (session.rating < 1 || session.rating > 5) {
      throw ArgumentError('Session rating must be between 1 and 5');
    }
  }

  Future<PracticeSession> createSession(PracticeSession session) async {
    _validateSession(session);
    final db = await _dbHelper.database;
    final id = await db.insert(
      DatabaseHelper.tableSessions,
      session.toMap()..remove('id'),
    );
    return session.copyWith(id: id);
  }

  Future<List<PracticeSession>> getAllSessions() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseHelper.tableSessions,
      orderBy: 'practiced_at_ms DESC, id DESC',
    );
    return rows.map(PracticeSession.fromMap).toList();
  }

  Future<List<PracticeSession>> getSessionsForSkill(int skillId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseHelper.tableSessions,
      where: 'skill_id = ?',
      whereArgs: [skillId],
      orderBy: 'practiced_at_ms DESC, id DESC',
    );
    return rows.map(PracticeSession.fromMap).toList();
  }

  Future<PracticeSession?> getSessionById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseHelper.tableSessions,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return PracticeSession.fromMap(rows.first);
  }

  Future<PracticeSession> updateSession(PracticeSession session) async {
    final id = session.id;
    if (id == null) {
      throw ArgumentError('Cannot update PracticeSession without an id');
    }
    _validateSession(session);
    final db = await _dbHelper.database;
    await db.update(
      DatabaseHelper.tableSessions,
      session.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [id],
    );
    return session;
  }

  Future<void> deleteSession(int id) async {
    final db = await _dbHelper.database;
    await db.delete(
      DatabaseHelper.tableSessions,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<bool> hasSessionOnLocalDay(int skillId, DateTime localDay) async {
    final start = SkillDateUtils.startOfLocalDay(localDay);
    final end = SkillDateUtils.addLocalDays(start, 1);
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseHelper.tableSessions,
      columns: ['id'],
      where: 'skill_id = ? AND practiced_at_ms >= ? AND practiced_at_ms < ?',
      whereArgs: [
        skillId,
        SkillDateUtils.toUtcMillis(start),
        SkillDateUtils.toUtcMillis(end),
      ],
      limit: 1,
    );
    return rows.isNotEmpty;
  }
}
