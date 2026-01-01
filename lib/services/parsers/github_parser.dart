import 'package:github/github.dart';

class GitHubParser {
  final GitHub _github;

  GitHubParser({String? token}) 
      : _github = GitHub(
          auth: token != null 
              ? Authentication.withToken(token) 
              : Authentication.anonymous(),
        );

  Future<List<Map<String, dynamic>>> parseAwesomeAITools() async {
    try {
      // Fetch from awesome-ai-tools repository
      final repo = RepositorySlug('ai-collection', 'awesome-ai-tools');
      final readme = await _github.repositories.getReadme(repo);
      final content = readme.content;
      
      // Decode base64 content
      if (content == null || content.isEmpty) return [];
      
      try {
        final bytes = Uri.decodeComponent(content).codeUnits;
        final decoded = String.fromCharCodes(bytes);
        return _parseMarkdownList(decoded);
      } catch (e) {
        return [];
      }
    } catch (e) {
      throw Exception('Failed to parse GitHub repository: $e');
    }
  }

  Future<List<Map<String, dynamic>>> parseRepository(
    String owner,
    String repo,
    String filePath,
  ) async {
    try {
      // Try to get README directly
      final readme = await _github.repositories.getReadme(RepositorySlug(owner, repo));
      final content = readme.content;
      if (content == null || content.isEmpty) return [];
      
      try {
        final bytes = Uri.decodeComponent(content).codeUnits;
        final decoded = String.fromCharCodes(bytes);
        return _parseMarkdownList(decoded);
      } catch (e) {
        return [];
      }
    } catch (e) {
      throw Exception('Failed to parse repository: $e');
    }
  }

  List<Map<String, dynamic>> _parseMarkdownList(String markdown) {
    final tools = <Map<String, dynamic>>[];
    final lines = markdown.split('\n');

    String? currentCategory;
    String? currentDescription;

    for (var line in lines) {
      line = line.trim();

      // Detect category headers
      if (line.startsWith('##') || line.startsWith('#')) {
        currentCategory = line.replaceAll('#', '').trim();
        continue;
      }

      // Parse list items (markdown links)
      if (line.startsWith('-') || line.startsWith('*')) {
        final match = RegExp(r'\[([^\]]+)\]\(([^\)]+)\)').firstMatch(line);
        if (match != null) {
          final name = match.group(1)?.trim() ?? '';
          final url = match.group(2)?.trim() ?? '';

          // Extract description if present
          final descMatch = RegExp(r'-\s*\[.*?\]\(.*?\)\s*-\s*(.+)$').firstMatch(line);
          final description = descMatch?.group(1)?.trim();

          if (name.isNotEmpty && url.isNotEmpty) {
            tools.add({
              'name': name,
              'url': url,
              'description': description ?? currentDescription,
              'category': currentCategory,
            });
          }
        }
      }
    }

    return tools;
  }
}

