import '../../data/models/ai_tool_model.dart';
import '../../data/repositories/ai_tool_repository.dart';

class DataMerger {
  final AIToolRepository _toolRepository = AIToolRepository();

  Future<MergeResult> mergeTools(
    List<AIToolModel> newTools,
    String sourceName,
  ) async {
    int added = 0;
    int updated = 0;
    int skipped = 0;

    final existingTools = await _toolRepository.getAllTools();

    for (var newTool in newTools) {
      try {
        // Check for duplicates by name and URL
        final duplicate = _findDuplicate(newTool, existingTools);

        if (duplicate != null) {
          // Update existing tool if new data is more complete
          if (_shouldUpdate(duplicate, newTool)) {
            final updatedTool = _mergeToolData(duplicate, newTool);
            final success = await _toolRepository.updateTool(updatedTool);
            if (success) {
              updated++;
            } else {
              skipped++;
            }
          } else {
            skipped++;
          }
        } else {
          // Add new tool
          final toolId = await _toolRepository.createTool(
            name: newTool.name,
            categoryIds: newTool.categoryIds.isNotEmpty 
                ? newTool.categoryIds 
                : (newTool.categoryId != null ? [newTool.categoryId!] : []),
            officialWebsiteUrl: newTool.officialWebsiteUrl,
            summary: newTool.summary,
            description: newTool.description,
            models: newTool.models,
            prosCons: newTool.prosCons,
          );
          if (toolId > 0) {
            added++;
          } else {
            skipped++;
          }
        }
      } catch (e) {
        skipped++;
        continue;
      }
    }

    return MergeResult(
      added: added,
      updated: updated,
      skipped: skipped,
    );
  }

  AIToolModel? _findDuplicate(AIToolModel tool, List<AIToolModel> existing) {
    for (var existing in existing) {
      // Match by name (case-insensitive, fuzzy)
      if (_normalizeName(tool.name) == _normalizeName(existing.name)) {
        return existing;
      }

      // Match by URL (exact or domain match)
      if (tool.officialWebsiteUrl.isNotEmpty &&
          existing.officialWebsiteUrl.isNotEmpty) {
        final toolDomain = _extractDomain(tool.officialWebsiteUrl);
        final existingDomain = _extractDomain(existing.officialWebsiteUrl);
        if (toolDomain == existingDomain && toolDomain.isNotEmpty) {
          return existing;
        }
      }
    }

    return null;
  }

  String _normalizeName(String name) {
    return name.toLowerCase().trim().replaceAll(RegExp(r'[^\w\s]'), '');
  }

  String _extractDomain(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.host.toLowerCase().replaceAll('www.', '');
    } catch (e) {
      return '';
    }
  }

  bool _shouldUpdate(AIToolModel existing, AIToolModel newTool) {
    // Update if new tool has more complete data
    final existingCompleteness = _calculateCompleteness(existing);
    final newCompleteness = _calculateCompleteness(newTool);

    return newCompleteness > existingCompleteness;
  }

  int _calculateCompleteness(AIToolModel tool) {
    int score = 0;
    if (tool.summary != null && tool.summary!.isNotEmpty) score += 1;
    if (tool.description != null && tool.description!.isNotEmpty) score += 2;
    if (tool.models != null && tool.models!.isNotEmpty) score += 1;
    if (tool.prosCons != null && tool.prosCons!.isNotEmpty) score += 1;
    return score;
  }

  AIToolModel _mergeToolData(AIToolModel existing, AIToolModel newTool) {
    return AIToolModel(
      id: existing.id,
      name: existing.name,
      categoryId: existing.categoryId,
      officialWebsiteUrl: existing.officialWebsiteUrl,
      summary: newTool.summary ?? existing.summary,
      description: newTool.description ?? existing.description,
      createdAt: existing.createdAt,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
      models: newTool.models ?? existing.models,
      prosCons: newTool.prosCons ?? existing.prosCons,
    );
  }
}

class MergeResult {
  final int added;
  final int updated;
  final int skipped;

  MergeResult({
    required this.added,
    required this.updated,
    required this.skipped,
  });

  int get total => added + updated + skipped;
}

