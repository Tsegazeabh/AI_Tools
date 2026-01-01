import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/constants/app_constants.dart';
import '../../models/pros_cons_model.dart';

class ProsConsDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insert(ProsConsModel prosCons) async {
    final db = await _dbHelper.database;
    return await db.insert(AppConstants.tableProsCons, prosCons.toMap());
  }

  Future<List<ProsConsModel>> findByToolId(int toolId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      AppConstants.tableProsCons,
      where: 'tool_id = ?',
      whereArgs: [toolId],
      orderBy: 'type ASC',
    );

    return maps.map((map) => ProsConsModel.fromMap(map)).toList();
  }

  Future<List<ProsConsModel>> findProsByToolId(int toolId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      AppConstants.tableProsCons,
      where: 'tool_id = ? AND type = ?',
      whereArgs: [toolId, 'pro'],
      orderBy: 'id ASC',
    );

    return maps.map((map) => ProsConsModel.fromMap(map)).toList();
  }

  Future<List<ProsConsModel>> findConsByToolId(int toolId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      AppConstants.tableProsCons,
      where: 'tool_id = ? AND type = ?',
      whereArgs: [toolId, 'con'],
      orderBy: 'id ASC',
    );

    return maps.map((map) => ProsConsModel.fromMap(map)).toList();
  }

  Future<int> update(ProsConsModel prosCons) async {
    final db = await _dbHelper.database;
    return await db.update(
      AppConstants.tableProsCons,
      prosCons.toMap(),
      where: 'id = ?',
      whereArgs: [prosCons.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      AppConstants.tableProsCons,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteByToolId(int toolId) async {
    final db = await _dbHelper.database;
    return await db.delete(
      AppConstants.tableProsCons,
      where: 'tool_id = ?',
      whereArgs: [toolId],
    );
  }

  Future<Map<int, List<ProsConsModel>>> findByToolIds(List<int> toolIds) async {
    if (toolIds.isEmpty) return {};
    
    final db = await _dbHelper.database;
    final placeholders = toolIds.map((_) => '?').join(',');
    final maps = await db.query(
      AppConstants.tableProsCons,
      where: 'tool_id IN ($placeholders)',
      whereArgs: toolIds,
      orderBy: 'tool_id ASC, type ASC',
    );

    final result = <int, List<ProsConsModel>>{};
    for (var map in maps) {
      final prosCons = ProsConsModel.fromMap(map);
      result.putIfAbsent(prosCons.toolId, () => []).add(prosCons);
    }
    return result;
  }
}

