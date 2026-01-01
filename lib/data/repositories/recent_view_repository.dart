import '../local/dao/recent_view_dao.dart';
import '../models/recent_view_model.dart';

class RecentViewRepository {
  final RecentViewDao _recentViewDao = RecentViewDao();

  // For authenticated users - persist to database
  Future<int> addRecentView(int userId, int toolId) async {
    final recentView = RecentViewModel(
      userId: userId,
      toolId: toolId,
      viewedAt: DateTime.now().millisecondsSinceEpoch,
    );
    return await _recentViewDao.insert(recentView);
  }

  Future<List<RecentViewModel>> getRecentViews(int userId, {int limit = 20}) async {
    return await _recentViewDao.findByUserId(userId, limit: limit);
  }

  Future<List<int>> getRecentViewToolIds(int userId, {int limit = 20}) async {
    final views = await getRecentViews(userId, limit: limit);
    return views.map((v) => v.toolId).toList();
  }

  Future<void> clearOldViews(int userId, {int daysToKeep = 30}) async {
    await _recentViewDao.clearOldViews(userId, daysToKeep: daysToKeep);
  }
}


