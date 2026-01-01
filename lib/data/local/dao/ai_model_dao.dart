import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/constants/app_constants.dart';
import '../../models/ai_model_model.dart';

class AIModelDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insert(AIModelModel model) async {
    final db = await _dbHelper.database;
    return await db.insert(AppConstants.tableAIModels, model.toMap());
  }

  Future<List<AIModelModel>> findByToolId(int toolId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      AppConstants.tableAIModels,
      where: 'tool_id = ?',
      whereArgs: [toolId],
      orderBy: 'model_name ASC',
    );

    return maps.map((map) => AIModelModel.fromMap(map)).toList();
  }

  Future<int> update(AIModelModel model) async {
    final db = await _dbHelper.database;
    return await db.update(
      AppConstants.tableAIModels,
      model.toMap(),
      where: 'id = ?',
      whereArgs: [model.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      AppConstants.tableAIModels,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteByToolId(int toolId) async {
    final db = await _dbHelper.database;
    return await db.delete(
      AppConstants.tableAIModels,
      where: 'tool_id = ?',
      whereArgs: [toolId],
    );
  }

  Future<Map<int, List<AIModelModel>>> findByToolIds(List<int> toolIds) async {
    if (toolIds.isEmpty) return {};
    
    final db = await _dbHelper.database;
    final placeholders = toolIds.map((_) => '?').join(',');
    final maps = await db.query(
      AppConstants.tableAIModels,
      where: 'tool_id IN ($placeholders)',
      whereArgs: toolIds,
      orderBy: 'tool_id ASC, model_name ASC',
    );

    final result = <int, List<AIModelModel>>{};
    for (var map in maps) {
      final model = AIModelModel.fromMap(map);
      result.putIfAbsent(model.toolId, () => []).add(model);
    }
    return result;
  }
}

