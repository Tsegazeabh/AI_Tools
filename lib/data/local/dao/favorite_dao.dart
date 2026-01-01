import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/constants/app_constants.dart';
import '../../models/favorite_model.dart';

class FavoriteDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insert(FavoriteModel favorite) async {
    final db = await _dbHelper.database;
    return await db.insert(AppConstants.tableFavorites, favorite.toMap());
  }

  Future<List<FavoriteModel>> findByUserId(int userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      AppConstants.tableFavorites,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );

    return maps.map((map) => FavoriteModel.fromMap(map)).toList();
  }

  Future<FavoriteModel?> findByUserAndTool(int userId, int toolId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      AppConstants.tableFavorites,
      where: 'user_id = ? AND tool_id = ?',
      whereArgs: [userId, toolId],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return FavoriteModel.fromMap(maps.first);
  }

  Future<bool> isFavorite(int userId, int toolId) async {
    final favorite = await findByUserAndTool(userId, toolId);
    return favorite != null;
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      AppConstants.tableFavorites,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteByUserAndTool(int userId, int toolId) async {
    final db = await _dbHelper.database;
    return await db.delete(
      AppConstants.tableFavorites,
      where: 'user_id = ? AND tool_id = ?',
      whereArgs: [userId, toolId],
    );
  }

  Future<int> deleteByUserId(int userId) async {
    final db = await _dbHelper.database;
    return await db.delete(
      AppConstants.tableFavorites,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
}


