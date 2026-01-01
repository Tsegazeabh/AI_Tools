import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;
import 'package:html/dom.dart';

class AIToolsScraper {
  final String baseUrl = 'https://ai.tools';

  Future<List<Map<String, dynamic>>> scrapeTools({int maxPages = 5}) async {
    final tools = <Map<String, dynamic>>[];

    try {
      for (int page = 1; page <= maxPages; page++) {
        final url = Uri.parse('$baseUrl?page=$page');
        final response = await http.get(url);

        if (response.statusCode == 200) {
          final document = html_parser.parse(response.body);
          final toolElements = document.querySelectorAll('.tool-card, .tool-item, [class*="tool"]');

          for (var element in toolElements) {
            final tool = _extractToolData(element);
            if (tool != null && tool['name'] != null) {
              tools.add(tool);
            }
          }

          // Check if there are more pages
          final nextPage = document.querySelector('a[rel="next"], .pagination .next');
          if (nextPage == null) break;
        } else {
          break;
        }
      }
    } catch (e) {
      throw Exception('Failed to scrape ai.tools: $e');
    }

    return tools;
  }

  Map<String, dynamic>? _extractToolData(Element element) {
    try {
      // Try to extract tool name
      final nameElement = element.querySelector('h2, h3, .tool-name, [class*="name"]');
      final name = nameElement?.text.trim();

      // Try to extract URL
      final linkElement = element.querySelector('a[href]');
      final url = linkElement?.attributes['href'];
      final fullUrl = url != null && url.startsWith('http')
          ? url
          : url != null
              ? '$baseUrl$url'
              : null;

      // Try to extract description
      final descElement = element.querySelector('p, .description, [class*="desc"]');
      final description = descElement?.text.trim();

      // Try to extract category
      final categoryElement = element.querySelector('.category, [class*="category"], .tag');
      final category = categoryElement?.text.trim();

      if (name != null && name.isNotEmpty) {
        return {
          'name': name,
          'url': fullUrl,
          'description': description,
          'category': category,
        };
      }
    } catch (e) {
      // Skip invalid elements
    }

    return null;
  }
}


