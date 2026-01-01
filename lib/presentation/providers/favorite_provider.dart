import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/favorite_repository.dart';
import '../../../data/repositories/recent_view_repository.dart';
import 'auth_provider.dart';

final favoriteRepositoryProvider = Provider<FavoriteRepository>((ref) {
  return FavoriteRepository();
});

final recentViewRepositoryProvider = Provider<RecentViewRepository>((ref) {
  return RecentViewRepository();
});

// Provider for guest favorites (in-memory only)
final guestFavoritesProvider = NotifierProvider<GuestFavoritesNotifier, Set<int>>(() {
  return GuestFavoritesNotifier();
});

class GuestFavoritesNotifier extends Notifier<Set<int>> {
  @override
  Set<int> build() {
    return <int>{};
  }

  void toggleFavorite(int toolId) {
    final newState = Set<int>.from(state);
    if (newState.contains(toolId)) {
      newState.remove(toolId);
    } else {
      newState.add(toolId);
    }
    state = newState;
  }

  bool isFavorite(int toolId) {
    return state.contains(toolId);
  }

  void clear() {
    state = <int>{};
  }
}

// Provider for authenticated user favorites
final userFavoritesProvider = FutureProvider<List<int>>((ref) async {
  final authService = ref.watch(authServiceProvider);
  final userId = await authService.getCurrentUserId();
  
  if (userId == null) {
    return [];
  }

  final repository = ref.watch(favoriteRepositoryProvider);
  return await repository.getFavoriteToolIds(userId);
});

// Combined provider that works for both authenticated and guest users
final favoritesProvider = Provider<AsyncValue<Set<int>>>((ref) {
  final authState = ref.watch(authStateProvider);
  final guestFavorites = ref.watch(guestFavoritesProvider);
  
  if (authState.isAuthenticated) {
    final userFavoritesAsync = ref.watch(userFavoritesProvider);
    return userFavoritesAsync.when(
      data: (favoriteIds) => AsyncValue.data(Set<int>.from(favoriteIds)),
      loading: () => AsyncValue.loading(),
      error: (error, stack) => AsyncValue.error(error, stack),
    );
  } else {
    return AsyncValue.data(guestFavorites);
  }
});

// Provider to check if a tool is favorited
final isFavoriteProvider = Provider.family<Future<bool>, int>((ref, toolId) async {
  final authService = ref.watch(authServiceProvider);
  final userId = await authService.getCurrentUserId();
  final authState = ref.watch(authStateProvider);
  
  if (authState.isAuthenticated && userId != null) {
    final repository = ref.watch(favoriteRepositoryProvider);
    return await repository.isFavorite(userId, toolId);
  } else {
    final guestFavorites = ref.watch(guestFavoritesProvider);
    return guestFavorites.contains(toolId);
  }
});

// Notifier for toggling favorites
final favoriteNotifierProvider = Provider<FavoriteNotifier>((ref) {
  return FavoriteNotifier(ref);
});

class FavoriteNotifier {
  final Ref _ref;

  FavoriteNotifier(this._ref);

  Future<void> toggleFavorite(int toolId) async {
    final authService = _ref.read(authServiceProvider);
    final userId = await authService.getCurrentUserId();
    final authState = _ref.read(authStateProvider);
    
    if (authState.isAuthenticated && userId != null) {
      // Authenticated user - persist to database
      final repository = _ref.read(favoriteRepositoryProvider);
      final isFavorite = await repository.isFavorite(userId, toolId);
      
      if (isFavorite) {
        await repository.removeFavorite(userId, toolId);
      } else {
        await repository.addFavorite(userId, toolId);
      }
      
      // Refresh the favorites list
      _ref.invalidate(userFavoritesProvider);
    } else {
      // Guest user - store in memory only
      _ref.read(guestFavoritesProvider.notifier).toggleFavorite(toolId);
    }
  }
}

// Provider for recent views (authenticated users only)
final recentViewsProvider = FutureProvider<List<int>>((ref) async {
  final authService = ref.watch(authServiceProvider);
  final userId = await authService.getCurrentUserId();
  
  if (userId == null) {
    return [];
  }

  final repository = ref.watch(recentViewRepositoryProvider);
  return await repository.getRecentViewToolIds(userId);
});

final recentViewNotifierProvider = Provider<RecentViewNotifier>((ref) {
  return RecentViewNotifier(ref);
});

class RecentViewNotifier {
  final Ref _ref;

  RecentViewNotifier(this._ref);

  Future<void> addRecentView(int toolId) async {
    final authService = _ref.read(authServiceProvider);
    final userId = await authService.getCurrentUserId();
    
    if (userId != null) {
      final repository = _ref.read(recentViewRepositoryProvider);
      await repository.addRecentView(userId, toolId);
      _ref.invalidate(recentViewsProvider);
    }
  }
}

