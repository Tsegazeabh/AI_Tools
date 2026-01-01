import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/constants/app_constants.dart';
import '../../models/recent_view_model.dart';

class RecentViewDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insert(RecentViewModel recentView) async {
    final db = await _dbHelper.database;
    
    // Check if view already exists for this user and tool
    final existing = await findByUserAndTool(recentView.userId, recentView.toolId);
    if (existing != null) {
      // Update the viewed_at timestamp
      return await db.update(
        AppConstants.tableRecentViews,
        recentView.toMap(),
        where: 'id = ?',
        whereArgs: [existing.id],
      );
    }
    
    return await db.insert(AppConstants.tableRecentViews, recentView.toMap());
  }

  Future<List<RecentViewModel>> findByUserId(int userId, {int limit = 20}) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      AppConstants.tableRecentViews,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'viewed_at DESC',
      limit: limit,
    );

    return maps.map((map) => RecentViewModel.fromMap(map)).toList();
  }

  Future<RecentViewModel?> findByUserAndTool(int userId, int toolId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      AppConstants.tableRecentViews,
      where: 'user_id = ? AND tool_id = ?',
      whereArgs: [userId, toolId],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return RecentViewModel.fromMap(maps.first);
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      AppConstants.tableRecentViews,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteByUserId(int userId) async {
    final db = await _dbHelper.database;
    return await db.delete(
      AppConstants.tableRecentViews,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  Future<int> clearOldViews(int userId, {int daysToKeep = 30}) async {
    final db = await _dbHelper.database;
    final cutoffTime = DateTime.now()
        .subtract(Duration(days: daysToKeep))
        .millisecondsSinceEpoch;
    
    return await db.delete(
      AppConstants.tableRecentViews,
      where: 'user_id = ? AND viewed_at < ?',
      whereArgs: [userId, cutoffTime],
    );
  }
}


