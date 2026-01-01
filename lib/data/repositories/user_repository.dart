import '../local/dao/user_dao.dart';
import '../models/user_model.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

class UserRepository {
  final UserDao _userDao = UserDao();

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<int> createUser({
    required String username,
    required String email,
    required String password,
  }) async {
    // Check if username already exists
    final existingUser = await _userDao.findByUsername(username);
    if (existingUser != null) {
      throw Exception('Username already exists');
    }

    // Check if email already exists
    final existingEmail = await _userDao.findByEmail(email);
    if (existingEmail != null) {
      throw Exception('Email already exists');
    }

    // Check if this is the first user - make them admin
    final allUsers = await _userDao.findAll();
    final isFirstUser = allUsers.isEmpty;

    final user = UserModel(
      username: username,
      email: email,
      passwordHash: _hashPassword(password),
      createdAt: DateTime.now().millisecondsSinceEpoch,
      role: isFirstUser ? UserRole.admin : UserRole.user,
    );

    return await _userDao.insert(user);
  }

  Future<UserModel?> login(String username, String password) async {
    final user = await _userDao.findByUsername(username);
    if (user == null) {
      return null;
    }

    final hashedPassword = _hashPassword(password);
    if (user.passwordHash != hashedPassword) {
      return null;
    }

    return user;
  }

  Future<UserModel?> getUserById(int id) async {
    return await _userDao.findById(id);
  }

  Future<UserModel?> getUserByEmail(String email) async {
    return await _userDao.findByEmail(email);
  }

  Future<bool> updateUser(UserModel user) async {
    final count = await _userDao.update(user);
    return count > 0;
  }

  Future<List<UserModel>> getAllUsers() async {
    return await _userDao.findAll();
  }

  Future<bool> deleteUser(int id) async {
    final count = await _userDao.delete(id);
    return count > 0;
  }
}

