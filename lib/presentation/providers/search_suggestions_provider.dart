import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/ai_tool_repository.dart';
import '../../../data/models/ai_tool_model.dart';

// Provider for search suggestions
// Returns top 5 matching AI tools as the user types
final searchSuggestionsProvider = FutureProvider.family<List<AIToolModel>, String>((ref, query) async {
  if (query.isEmpty || query.length < 2) {
    return [];
  }

  final repository = AIToolRepository();
  final tools = await repository.getAllTools(
    searchQuery: query,
  );

  // Limit to top 5 suggestions for better UX
  return tools.take(5).toList();
});

