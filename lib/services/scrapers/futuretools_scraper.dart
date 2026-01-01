import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;
import 'package:html/dom.dart';

class FutureToolsScraper {
  final String baseUrl = 'https://futuretools.io';

  Future<List<Map<String, dynamic>>> scrapeTools({int maxPages = 5}) async {
    final tools = <Map<String, dynamic>>[];

    try {
      for (int page = 1; page <= maxPages; page++) {
        final url = Uri.parse('$baseUrl?page=$page');
        final response = await http.get(url);

        if (response.statusCode == 200) {
          final document = html_parser.parse(response.body);
          final toolElements = document.querySelectorAll(
            '.tool, .tool-card, article, [class*="tool"], [data-tool]',
          );

          for (var element in toolElements) {
            final tool = _extractToolData(element);
            if (tool != null && tool['name'] != null) {
              tools.add(tool);
            }
          }

          // Check if there are more pages
          final nextPage = document.querySelector('a[rel="next"], .pagination .next, .load-more');
          if (nextPage == null) break;
        } else {
          break;
        }
      }
    } catch (e) {
      throw Exception('Failed to scrape futuretools.io: $e');
    }

    return tools;
  }

  Map<String, dynamic>? _extractToolData(Element element) {
    try {
      // Try to extract tool name
      final nameElement = element.querySelector('h1, h2, h3, .title, [class*="title"], [class*="name"]');
      final name = nameElement?.text.trim();

      // Try to extract URL
      final linkElement = element.querySelector('a[href]');
      String? url = linkElement?.attributes['href'];
      
      // Also check for data attributes
      if (url == null) {
        url = element.attributes['data-url'] ?? element.attributes['href'];
      }

      final fullUrl = url != null && url.startsWith('http')
          ? url
          : url != null
              ? '$baseUrl$url'
              : null;

      // Try to extract description
      final descElement = element.querySelector('p, .description, [class*="desc"], .summary');
      final description = descElement?.text.trim();

      // Try to extract category/tags
      final categoryElements = element.querySelectorAll('.tag, .category, [class*="tag"], [class*="category"]');
      final categories = categoryElements.map((e) => e.text.trim()).where((c) => c.isNotEmpty).toList();
      final category = categories.isNotEmpty ? categories.first : null;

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


