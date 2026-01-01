import '../local/dao/category_dao.dart';
import '../models/category_model.dart';

class CategoryRepository {
  final CategoryDao _categoryDao = CategoryDao();

  Future<int> createCategory({
    required String name,
    String? description,
    String? iconName,
    int? userId,
  }) async {
    // Check if category already exists
    final existing = await _categoryDao.findByName(name);
    if (existing != null) {
      throw Exception('Category already exists');
    }

    final category = CategoryModel(
      name: name,
      description: description,
      iconName: iconName,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      userId: userId,
    );

    return await _categoryDao.insert(category);
  }

  Future<List<CategoryModel>> getAllCategories({int? userId}) async {
    return await _categoryDao.findAll(userId: userId);
  }

  Future<CategoryModel?> getCategoryById(int id) async {
    return await _categoryDao.findById(id);
  }

  Future<bool> updateCategory(CategoryModel category) async {
    final count = await _categoryDao.update(category);
    return count > 0;
  }

  Future<bool> deleteCategory(int id) async {
    final count = await _categoryDao.delete(id);
    return count > 0;
  }
}


