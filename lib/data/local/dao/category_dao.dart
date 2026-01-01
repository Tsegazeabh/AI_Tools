import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/constants/app_constants.dart';
import '../../models/category_model.dart';

class CategoryDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insert(CategoryModel category) async {
    final db = await _dbHelper.database;
    return await db.insert(AppConstants.tableCategories, category.toMap());
  }

  Future<List<CategoryModel>> findAll({int? userId}) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps;

    if (userId != null) {
      maps = await db.query(
        AppConstants.tableCategories,
        where: 'user_id = ? OR user_id IS NULL',
        whereArgs: [userId],
        orderBy: 'name ASC',
      );
    } else {
      maps = await db.query(
        AppConstants.tableCategories,
        orderBy: 'name ASC',
      );
    }

    return maps.map((map) => CategoryModel.fromMap(map)).toList();
  }

  Future<CategoryModel?> findById(int id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      AppConstants.tableCategories,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return CategoryModel.fromMap(maps.first);
  }

  Future<CategoryModel?> findByName(String name) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      AppConstants.tableCategories,
      where: 'name = ?',
      whereArgs: [name],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return CategoryModel.fromMap(maps.first);
  }

  Future<int> update(CategoryModel category) async {
    final db = await _dbHelper.database;
    return await db.update(
      AppConstants.tableCategories,
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      AppConstants.tableCategories,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}


