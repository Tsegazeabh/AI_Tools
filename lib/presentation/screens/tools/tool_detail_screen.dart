import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/tool_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../widgets/navigation_actions.dart';
import '../../../data/models/pros_cons_model.dart';

class ToolDetailScreen extends ConsumerWidget {
  final int toolId;

  const ToolDetailScreen({
    super.key,
    required this.toolId,
  });

  Future<void> _launchURL(String url, BuildContext context) async {
    try {
      // Ensure URL has a scheme
      String formattedUrl = url;
      if (!url.startsWith('http://') && !url.startsWith('https://')) {
        formattedUrl = 'https://$url';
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
              content: Text('Cannot open URL: $url'),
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
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toolAsync = ref.watch(toolProvider(toolId));
    final authState = ref.watch(authStateProvider);
    final isAdminAsync = ref.watch(isAdminProvider);
    final favoritesAsync = ref.watch(favoritesProvider);
    final isFavorite = favoritesAsync.value?.contains(toolId) ?? false;
    final favoriteNotifier = ref.read(favoriteNotifierProvider);
    final recentViewNotifier = ref.read(recentViewNotifierProvider);

    // Track recent view for authenticated users
    if (authState.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        recentViewNotifier.addRecentView(toolId);
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tool Details'),
        leading: NavigationActions.buildLeading(context),
        actions: [
          ...NavigationActions.buildAppBarActions(context),
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : null,
            ),
            onPressed: () async {
              await favoriteNotifier.toggleFavorite(toolId);
              if (!authState.isAuthenticated && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Sign in to save favorites permanently'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
          ),
          IconButton(
            icon: const Icon(Icons.compare_arrows),
            onPressed: () {
              GoRouter.of(context).go('/comparison?tool1Id=$toolId');
            },
            tooltip: 'Compare',
          ),
        ],
      ),
      body: toolAsync.when(
        data: (tool) {
          if (tool == null) {
            return const Center(child: Text('Tool not found'));
          }

          final pros = tool.prosCons
                  ?.where((pc) => pc.type == ProsConsType.pro)
                  .toList() ??
              [];
          final cons = tool.prosCons
                  ?.where((pc) => pc.type == ProsConsType.con)
                  .toList() ??
              [];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tool.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 16),
                if (tool.summary != null) ...[
                  Text(
                    'Summary',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tool.summary!,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                ],
                Row(
                  children: [
                    Expanded(
                      child:                 ElevatedButton.icon(
                  onPressed: () => _launchURL(tool.officialWebsiteUrl, context),
                        icon: const Icon(Icons.open_in_new),
                        label: const Text('Visit Official Website'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite ? Colors.red : null,
                        size: 32,
                      ),
                      onPressed: () async {
                        await favoriteNotifier.toggleFavorite(toolId);
                        if (!authState.isAuthenticated && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Sign in to save favorites permanently'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
                    ),
                  ],
                ),
                if (!authState.isAuthenticated) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, size: 16, color: Colors.blue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Sign in to save favorites permanently',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.blue.shade900,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                if (tool.description != null) ...[
                  Text(
                    'Description',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tool.description!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                ],
                if (tool.models != null && tool.models!.isNotEmpty) ...[
                  Text(
                    'AI Models Used',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  ...tool.models!.map((model) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(model.modelName),
                        subtitle: model.modelVersion != null
                            ? Text('Version: ${model.modelVersion}')
                            : null,
                        trailing: model.description != null
                            ? IconButton(
                                icon: const Icon(Icons.info_outline),
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: Text(model.modelName),
                                      content: Text(model.description!),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context),
                                          child: const Text('Close'),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              )
                            : null,
                      ),
                    );
                  }),
                  const SizedBox(height: 24),
                ],
                if (pros.isNotEmpty) ...[
                  Text(
                    'Pros',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  ...pros.map((pro) {
                    return Card(
                      color: Colors.green.shade50,
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const Icon(Icons.check_circle, color: Colors.green),
                        title: Text(pro.content),
                      ),
                    );
                  }),
                  const SizedBox(height: 24),
                ],
                if (cons.isNotEmpty) ...[
                  Text(
                    'Cons',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  ...cons.map((con) {
                    return Card(
                      color: Colors.red.shade50,
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const Icon(Icons.cancel, color: Colors.red),
                        title: Text(con.content),
                      ),
                    );
                  }),
                  const SizedBox(height: 24),
                ],
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),
      ),
      floatingActionButton: isAdminAsync.when(
        data: (isAdmin) => isAdmin
            ? FloatingActionButton(
                onPressed: () {
                  GoRouter.of(context).go('/tools/edit/$toolId');
                },
                child: const Icon(Icons.edit),
              )
            : const SizedBox.shrink(),
        loading: () => const SizedBox.shrink(),
        error: (_, __) => const SizedBox.shrink(),
      ),
    );
  }
}

