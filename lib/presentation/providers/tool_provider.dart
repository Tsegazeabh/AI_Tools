import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/ai_tool_repository.dart';
import '../../../data/models/ai_tool_model.dart';
import 'auth_provider.dart';

final aiToolRepositoryProvider = Provider<AIToolRepository>((ref) {
  return AIToolRepository();
});

final toolsProvider = FutureProvider.family<List<AIToolModel>, ToolFilter>((ref, filter) async {
  // #region agent log
  try {
    final logFile = File(r'c:\MY FILES\Applications\AI_Tools\.cursor\debug.log');
    await logFile.writeAsString('${jsonEncode({"id":"log_tools_provider_entry","timestamp":DateTime.now().millisecondsSinceEpoch,"location":"tool_provider.dart:toolsProvider","message":"ToolsProvider started","data":{"categoryId":filter.categoryId,"searchQuery":filter.searchQuery},"sessionId":"debug-session","runId":"run1","hypothesisId":"A"})}\n', mode: FileMode.append);
  } catch (e) {}
  // #endregion
  
  final repository = ref.watch(aiToolRepositoryProvider);
  // #region agent log
  try {
    final logFile = File(r'c:\MY FILES\Applications\AI_Tools\.cursor\debug.log');
    await logFile.writeAsString('${jsonEncode({"id":"log_tools_provider_repo","timestamp":DateTime.now().millisecondsSinceEpoch,"location":"tool_provider.dart:toolsProvider","message":"Repository obtained","data":{},"sessionId":"debug-session","runId":"run1","hypothesisId":"A"})}\n', mode: FileMode.append);
  } catch (e) {}
  // #endregion
  
  // Try to get userId, but don't block on auth state
  int? userId;
  try {
    final authService = ref.read(authServiceProvider);
    userId = await authService.getCurrentUserId();
    // #region agent log
    try {
      final logFile = File(r'c:\MY FILES\Applications\AI_Tools\.cursor\debug.log');
      await logFile.writeAsString('${jsonEncode({"id":"log_tools_provider_user_id","timestamp":DateTime.now().millisecondsSinceEpoch,"location":"tool_provider.dart:toolsProvider","message":"User ID check completed","data":{"userId":userId},"sessionId":"debug-session","runId":"run1","hypothesisId":"A"})}\n', mode: FileMode.append);
    } catch (e) {}
    // #endregion
  } catch (e) {
    // #region agent log
    try {
      final logFile = File(r'c:\MY FILES\Applications\AI_Tools\.cursor\debug.log');
      await logFile.writeAsString('${jsonEncode({"id":"log_tools_provider_user_error","timestamp":DateTime.now().millisecondsSinceEpoch,"location":"tool_provider.dart:toolsProvider","message":"Error getting user ID, continuing with null","data":{"error":e.toString()},"sessionId":"debug-session","runId":"run1","hypothesisId":"A"})}\n', mode: FileMode.append);
    } catch (e2) {}
    // #endregion
    // Continue with userId = null if there's an error
    userId = null;
  }
  
  // #region agent log
  try {
    final logFile = File(r'c:\MY FILES\Applications\AI_Tools\.cursor\debug.log');
    await logFile.writeAsString('${jsonEncode({"id":"log_tools_provider_before_query","timestamp":DateTime.now().millisecondsSinceEpoch,"location":"tool_provider.dart:toolsProvider","message":"Before getAllTools call","data":{"categoryId":filter.categoryId,"userId":userId,"searchQuery":filter.searchQuery},"sessionId":"debug-session","runId":"run1","hypothesisId":"B"})}\n', mode: FileMode.append);
  } catch (e) {}
  // #endregion
  
  final tools = await repository.getAllTools(
    categoryId: filter.categoryId,
    userId: userId,
    searchQuery: filter.searchQuery,
  );
  
  // #region agent log
  try {
    final logFile = File(r'c:\MY FILES\Applications\AI_Tools\.cursor\debug.log');
    await logFile.writeAsString('${jsonEncode({"id":"log_tools_provider_result","timestamp":DateTime.now().millisecondsSinceEpoch,"location":"tool_provider.dart:toolsProvider","message":"Tools query completed","data":{"count":tools.length},"sessionId":"debug-session","runId":"run1","hypothesisId":"B"})}\n', mode: FileMode.append);
  } catch (e) {}
  // #endregion
  
  return tools;
});

final toolProvider = FutureProvider.family<AIToolModel?, int>((ref, id) async {
  final repository = ref.watch(aiToolRepositoryProvider);
  return await repository.getToolById(id);
});

class ToolFilter {
  final int? categoryId;
  final String? searchQuery;

  ToolFilter({
    this.categoryId,
    this.searchQuery,
  });

  ToolFilter copyWith({
    int? categoryId,
    String? searchQuery,
  }) {
    return ToolFilter(
      categoryId: categoryId ?? this.categoryId,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ToolFilter &&
        other.categoryId == categoryId &&
        other.searchQuery == searchQuery;
  }

  @override
  int get hashCode => categoryId.hashCode ^ searchQuery.hashCode;
}

