import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/sync/sync_service.dart';
import '../../data/models/sync/sync_history_model.dart';

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService();
});

final syncHistoryProvider = FutureProvider<List<SyncHistoryModel>>((ref) async {
  final syncService = ref.watch(syncServiceProvider);
  return await syncService.getSyncHistory();
});

class SyncState {
  final bool isSyncing;
  final SyncSource? currentSource;
  final Map<SyncSource, SyncResult> results;
  final String? error;

  SyncState({
    this.isSyncing = false,
    this.currentSource,
    Map<SyncSource, SyncResult>? results,
    this.error,
  }) : results = results ?? {};

  SyncState copyWith({
    bool? isSyncing,
    SyncSource? currentSource,
    Map<SyncSource, SyncResult>? results,
    String? error,
    bool clearError = false,
  }) {
    return SyncState(
      isSyncing: isSyncing ?? this.isSyncing,
      currentSource: currentSource ?? this.currentSource,
      results: results ?? this.results,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class SyncNotifier extends Notifier<SyncState> {
  @override
  SyncState build() {
    return SyncState();
  }

  Future<void> syncFromSource(SyncSource source) async {
    state = state.copyWith(
      isSyncing: true,
      currentSource: source,
      clearError: true,
    );

    try {
      final syncService = ref.read(syncServiceProvider);
      final result = await syncService.syncFromSource(source);
      state = state.copyWith(
        isSyncing: false,
        currentSource: null,
        results: {...state.results, source: result},
      );
    } catch (e) {
      state = state.copyWith(
        isSyncing: false,
        currentSource: null,
        error: e.toString(),
      );
    }
  }

  Future<void> syncFromSources(List<SyncSource> sources) async {
    state = state.copyWith(
      isSyncing: true,
      clearError: true,
    );

    try {
      final syncService = ref.read(syncServiceProvider);
      await syncService.syncFromSources(
        sources,
        onProgress: (source, result) {
          state = state.copyWith(
            currentSource: source,
            results: {...state.results, source: result},
          );
        },
      );

      state = state.copyWith(
        isSyncing: false,
        currentSource: null,
      );
    } catch (e) {
      state = state.copyWith(
        isSyncing: false,
        currentSource: null,
        error: e.toString(),
      );
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void clearResults() {
    state = state.copyWith(results: {});
  }
}

final syncStateProvider = NotifierProvider<SyncNotifier, SyncState>(() {
  return SyncNotifier();
});

