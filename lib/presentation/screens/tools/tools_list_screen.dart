import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/tool_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/tool_card.dart';
import '../../widgets/navigation_actions.dart';

class ToolsListScreen extends ConsumerWidget {
  final int? categoryId;

  const ToolsListScreen({
    super.key,
    this.categoryId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ToolFilter(categoryId: categoryId);
    final toolsAsync = ref.watch(toolsProvider(filter));
    final isAdminAsync = ref.watch(isAdminProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(categoryId != null ? 'AI Tools' : 'All Tools'),
        leading: NavigationActions.buildLeading(context),
        actions: NavigationActions.buildAppBarActions(context),
      ),
      body: toolsAsync.when(
        data: (tools) {
          if (tools.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.psychology, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'No tools found',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text('No AI tools available in this category'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tools.length,
            itemBuilder: (context, index) {
              final tool = tools[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: ToolCard(tool: tool),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(toolsProvider(filter)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: isAdminAsync.when(
        data: (isAdmin) => isAdmin
            ? FloatingActionButton.extended(
                onPressed: () {
                  GoRouter.of(context).go(
                    '/tools/add${categoryId != null ? '?categoryId=$categoryId' : ''}',
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Add Tool'),
              )
            : const SizedBox.shrink(),
        loading: () => const SizedBox.shrink(),
        error: (_, __) => const SizedBox.shrink(),
      ),
    );
  }
}

