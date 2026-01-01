import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/models/user_model.dart';

class AuthService {
  final UserRepository _userRepository = UserRepository();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const String _userIdKey = 'user_id';
  static const String _usernameKey = 'username';

  Future<bool> register({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final userId = await _userRepository.createUser(
        username: username,
        email: email,
        password: password,
      );
      
      if (userId > 0) {
        await _storage.write(key: _userIdKey, value: userId.toString());
        await _storage.write(key: _usernameKey, value: username);
        return true;
      }
      return false;
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> login(String username, String password) async {
    try {
      final user = await _userRepository.login(username, password);
      
      if (user != null && user.id != null) {
        await _storage.write(key: _userIdKey, value: user.id.toString());
        await _storage.write(key: _usernameKey, value: user.username);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: _userIdKey);
    await _storage.delete(key: _usernameKey);
  }

  Future<int?> getCurrentUserId() async {
    final userIdStr = await _storage.read(key: _userIdKey);
    if (userIdStr == null) return null;
    return int.tryParse(userIdStr);
  }

  Future<String?> getCurrentUsername() async {
    return await _storage.read(key: _usernameKey);
  }

  Future<UserModel?> getCurrentUser() async {
    final userId = await getCurrentUserId();
    if (userId == null) return null;
    return await _userRepository.getUserById(userId);
  }

  Future<bool> isAuthenticated() async {
    final userId = await getCurrentUserId();
    return userId != null;
  }
}


