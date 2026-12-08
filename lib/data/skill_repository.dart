import '../models/skill.dart';
import 'database_helper.dart';

/// SQLite repository for [Skill] persistence.
class SkillRepository {
  SkillRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  Future<Skill> createSkill(Skill skill) async {
    final db = await _dbHelper.database;
    if (skill.name.trim().isEmpty) {
      throw ArgumentError('Skill name cannot be empty');
    }
    return db.transaction((txn) async {
      if (skill.isFocus) {
        await txn.update(DatabaseHelper.tableSkills, {'is_focus': 0});
      }
      final id = await txn.insert(
        DatabaseHelper.tableSkills,
        skill.copyWith().toMap()..remove('id'),
      );
      return skill.copyWith(id: id);
    });
  }

  Future<List<Skill>> getAllSkills() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseHelper.tableSkills,
      orderBy: 'is_focus DESC, name COLLATE NOCASE ASC',
    );
    return rows.map(Skill.fromMap).toList();
  }

  Future<Skill?> getSkillById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseHelper.tableSkills,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Skill.fromMap(rows.first);
  }

  Future<Skill> updateSkill(Skill skill) async {
    final id = skill.id;
    if (id == null) {
      throw ArgumentError('Cannot update Skill without an id');
    }
    if (skill.name.trim().isEmpty) {
      throw ArgumentError('Skill name cannot be empty');
    }
    final db = await _dbHelper.database;
    return db.transaction((txn) async {
      if (skill.isFocus) {
        await txn.update(
          DatabaseHelper.tableSkills,
          {'is_focus': 0},
          where: 'id != ?',
          whereArgs: [id],
        );
      }
      await txn.update(
        DatabaseHelper.tableSkills,
        skill.toMap()..remove('id'),
        where: 'id = ?',
        whereArgs: [id],
      );
      return skill;
    });
  }

  Future<void> deleteSkill(int id) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.delete(
        DatabaseHelper.tableSessions,
        where: 'skill_id = ?',
        whereArgs: [id],
      );
      await txn.delete(
        DatabaseHelper.tableSkills,
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  Future<List<Skill>> searchSkillsByName(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return getAllSkills();
    }
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseHelper.tableSkills,
      where: 'LOWER(name) LIKE ?',
      whereArgs: ['%${trimmed.toLowerCase()}%'],
      orderBy: 'is_focus DESC, name COLLATE NOCASE ASC',
    );
    return rows.map(Skill.fromMap).toList();
  }

  Future<void> setFocusSkill(int skillId) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.update(DatabaseHelper.tableSkills, {'is_focus': 0});
      await txn.update(
        DatabaseHelper.tableSkills,
        {'is_focus': 1},
        where: 'id = ?',
        whereArgs: [skillId],
      );
    });
  }

  Future<void> clearFocusSkill() async {
    final db = await _dbHelper.database;
    await db.update(DatabaseHelper.tableSkills, {'is_focus': 0});
  }
}
