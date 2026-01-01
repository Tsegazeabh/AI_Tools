import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/category_repository.dart';
import '../../../data/models/category_model.dart';
import 'auth_provider.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository();
});

final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  final repository = ref.watch(categoryRepositoryProvider);
  final authState = ref.watch(authStateProvider);
  final userId = authState.isAuthenticated
      ? await ref.read(authServiceProvider).getCurrentUserId()
      : null;
  return await repository.getAllCategories(userId: userId);
});

final categoryProvider = FutureProvider.family<CategoryModel?, int>((ref, id) async {
  final repository = ref.watch(categoryRepositoryProvider);
  return await repository.getCategoryById(id);
});


