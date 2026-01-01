import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';

class AuthGuard {
  static Future<String?> requireAdmin(WidgetRef ref) async {
    final isAdmin = await ref.read(isAdminProvider.future);
    if (!isAdmin) {
      return '/home';
    }
    return null;
  }

  static Future<String?> requireAuth(WidgetRef ref) async {
    final isAuthenticated = await ref.read(isAuthenticatedProvider.future);
    if (!isAuthenticated) {
      return '/home';
    }
    return null;
  }
}

