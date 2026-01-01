import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/ai_tool_model.dart';
import '../providers/favorite_provider.dart';
import '../providers/auth_provider.dart';

class ToolCard extends ConsumerWidget {
  final AIToolModel tool;

  const ToolCard({
    super.key,
    required this.tool,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final favoritesAsync = ref.watch(favoritesProvider);
    final isFavorite = favoritesAsync.value?.contains(tool.id) ?? false;
    final favoriteNotifier = ref.read(favoriteNotifierProvider);

    return Card(
      child: InkWell(
        onTap: () {
          if (tool.id != null) {
            GoRouter.of(context).go('/tools/${tool.id}');
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tool.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : null,
                    ),
                    onPressed: () async {
                      if (tool.id != null) {
                        await favoriteNotifier.toggleFavorite(tool.id!);
                        if (!authState.isAuthenticated && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Sign in to save favorites permanently',
                              ),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      }
                    },
                    tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
                  ),
                  IconButton(
                    icon: const Icon(Icons.open_in_new),
                    onPressed: () async {
                      try {
                        // Ensure URL has a scheme
                        String formattedUrl = tool.officialWebsiteUrl;
                        if (!formattedUrl.startsWith('http://') && 
                            !formattedUrl.startsWith('https://')) {
                          formattedUrl = 'https://$formattedUrl';
                        }
                        
                        final uri = Uri.parse(formattedUrl);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        } else {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Cannot open URL: ${tool.officialWebsiteUrl}'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error opening URL: ${e.toString()}'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
                    tooltip: 'Visit website',
                  ),
                ],
              ),
              if (tool.summary != null) ...[
                const SizedBox(height: 8),
                Text(
                  tool.summary!,
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (tool.models != null && tool.models!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  children: tool.models!.take(3).map((model) {
                    return Chip(
                      label: Text(
                        '${model.modelName}${model.modelVersion != null ? ' ${model.modelVersion}' : ''}',
                      ),
                      labelStyle: const TextStyle(fontSize: 12),
                      visualDensity: VisualDensity.compact,
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

