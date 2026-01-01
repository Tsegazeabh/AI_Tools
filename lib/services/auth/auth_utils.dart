import '../../data/models/user_model.dart';
import '../../services/auth/auth_service.dart';

class AuthUtils {
  static Future<bool> isAdmin(AuthService authService) async {
    final userId = await authService.getCurrentUserId();
    if (userId == null) return false;
    
    final user = await authService.getCurrentUser();
    return user?.isAdmin ?? false;
  }

  static bool isAdminSync(UserModel? user) {
    return user?.isAdmin ?? false;
  }
}


