import '../local/dao/favorite_dao.dart';
import '../models/favorite_model.dart';

class FavoriteRepository {
  final FavoriteDao _favoriteDao = FavoriteDao();

  // For authenticated users - persist to database
  Future<int> addFavorite(int userId, int toolId) async {
    final favorite = FavoriteModel(
      userId: userId,
      toolId: toolId,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    return await _favoriteDao.insert(favorite);
  }

  Future<bool> removeFavorite(int userId, int toolId) async {
    final count = await _favoriteDao.deleteByUserAndTool(userId, toolId);
    return count > 0;
  }

  Future<List<FavoriteModel>> getFavorites(int userId) async {
    return await _favoriteDao.findByUserId(userId);
  }

  Future<bool> isFavorite(int userId, int toolId) async {
    return await _favoriteDao.isFavorite(userId, toolId);
  }

  Future<List<int>> getFavoriteToolIds(int userId) async {
    final favorites = await getFavorites(userId);
    return favorites.map((f) => f.toolId).toList();
  }
}


