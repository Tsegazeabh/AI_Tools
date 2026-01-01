import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/constants/app_constants.dart';
import '../../models/user_model.dart';

class UserDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insert(UserModel user) async {
    final db = await _dbHelper.database;
    return await db.insert(AppConstants.tableUsers, user.toMap());
  }

  Future<UserModel?> findByUsername(String username) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      AppConstants.tableUsers,
      where: 'username = ?',
      whereArgs: [username],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  Future<UserModel?> findByEmail(String email) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      AppConstants.tableUsers,
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  Future<UserModel?> findById(int id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      AppConstants.tableUsers,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  Future<List<UserModel>> findAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      AppConstants.tableUsers,
      orderBy: 'created_at ASC',
    );

    return maps.map((map) => UserModel.fromMap(map)).toList();
  }

  Future<int> update(UserModel user) async {
    final db = await _dbHelper.database;
    return await db.update(
      AppConstants.tableUsers,
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      AppConstants.tableUsers,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

