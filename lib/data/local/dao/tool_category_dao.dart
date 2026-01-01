import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/constants/app_constants.dart';

class ToolCategoryDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insert(int toolId, int categoryId) async {
    final db = await _dbHelper.database;
    return await db.insert(
      AppConstants.tableToolCategories,
      {
        'tool_id': toolId,
        'category_id': categoryId,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List<int>> getCategoryIdsByToolId(int toolId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      AppConstants.tableToolCategories,
      columns: ['category_id'],
      where: 'tool_id = ?',
      whereArgs: [toolId],
    );
    return maps.map((map) => map['category_id'] as int).toList();
  }

  Future<List<int>> getToolIdsByCategoryId(int categoryId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      AppConstants.tableToolCategories,
      columns: ['tool_id'],
      where: 'category_id = ?',
      whereArgs: [categoryId],
    );
    return maps.map((map) => map['tool_id'] as int).toList();
  }

  Future<int> deleteByToolId(int toolId) async {
    final db = await _dbHelper.database;
    return await db.delete(
      AppConstants.tableToolCategories,
      where: 'tool_id = ?',
      whereArgs: [toolId],
    );
  }

  Future<int> deleteByCategoryId(int categoryId) async {
    final db = await _dbHelper.database;
    return await db.delete(
      AppConstants.tableToolCategories,
      where: 'category_id = ?',
      whereArgs: [categoryId],
    );
  }

  Future<int> delete(int toolId, int categoryId) async {
    final db = await _dbHelper.database;
    return await db.delete(
      AppConstants.tableToolCategories,
      where: 'tool_id = ? AND category_id = ?',
      whereArgs: [toolId, categoryId],
    );
  }

  Future<void> setToolCategories(int toolId, List<int> categoryIds) async {
    // Delete existing categories for this tool
    await deleteByToolId(toolId);
    
    // Insert new categories
    for (final categoryId in categoryIds) {
      await insert(toolId, categoryId);
    }
  }
}


