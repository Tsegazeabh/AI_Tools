import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/sync_provider.dart';
import '../../widgets/navigation_actions.dart';
import '../../../services/sync/sync_service.dart';
import '../../../data/models/sync/sync_history_model.dart';

class SyncScreen extends ConsumerStatefulWidget {
  const SyncScreen({super.key});

  @override
  ConsumerState<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends ConsumerState<SyncScreen> {
  final Set<SyncSource> _selectedSources = {
    SyncSource.aitoolsApi,
    SyncSource.aitoolsScraper,
    SyncSource.github,
  };

  @override
  Widget build(BuildContext context) {
    final syncState = ref.watch(syncStateProvider);
    final syncHistoryAsync = ref.watch(syncHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sync AI Tools'),
        leading: NavigationActions.buildLeading(context, showBack: false),
        actions: [
          ...NavigationActions.buildAppBarActions(context),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              GoRouter.of(context).go('/sync/settings');
            },
            tooltip: 'Sync Settings',
          ),
        ],
      ),
      body: Column(
        children: [
          // Source Selection
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Sources',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ...SyncSource.values.map((source) {
                    return CheckboxListTile(
                      title: Text(_getSourceName(source)),
                      subtitle: Text(_getSourceDescription(source)),
                      value: _selectedSources.contains(source),
                      onChanged: (value) {
                        setState(() {
                          if (value == true) {
                            _selectedSources.add(source);
                          } else {
                            _selectedSources.remove(source);
                          }
                        });
                      },
                    );
                  }),
                ],
              ),
            ),
          ),

          // Sync Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: syncState.isSyncing || _selectedSources.isEmpty
                    ? null
                    : () {
                        ref.read(syncStateProvider.notifier).syncFromSources(
                              _selectedSources.toList(),
                            );
                      },
                icon: syncState.isSyncing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync),
                label: Text(syncState.isSyncing ? 'Syncing...' : 'Sync Now'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ),

          // Progress
          if (syncState.isSyncing && syncState.currentSource != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: LinearProgressIndicator(
                value: null,
                backgroundColor: Colors.grey[300],
              ),
            ),

          // Results
          if (syncState.results.isNotEmpty)
            Expanded(
              child: Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sync Results',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.builder(
                          itemCount: syncState.results.length,
                          itemBuilder: (context, index) {
                            final entry =
                                syncState.results.entries.elementAt(index);
                            final result = entry.value;
                            return ListTile(
                              leading: Icon(
                                result.isSuccess
                                    ? Icons.check_circle
                                    : result.isFailed
                                        ? Icons.error
                                        : Icons.warning,
                                color: result.isSuccess
                                    ? Colors.green
                                    : result.isFailed
                                        ? Colors.red
                                        : Colors.orange,
                              ),
                              title: Text(_getSourceName(entry.key)),
                              subtitle: Text(
                                'Added: ${result.toolsAdded}, Updated: ${result.toolsUpdated}',
                              ),
                              trailing: result.errorMessage != null
                                  ? IconButton(
                                      icon: const Icon(Icons.info_outline),
                                      onPressed: () {
                                        showDialog(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            title: const Text('Error Details'),
                                            content: Text(result.errorMessage!),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(context),
                                                child: const Text('Close'),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    )
                                  : null,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Sync History
          Expanded(
            child: syncHistoryAsync.when(
              data: (history) {
                if (history.isEmpty) {
                  return const Center(
                    child: Text('No sync history yet'),
                  );
                }
                return ListView.builder(
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    final item = history[index];
                    return ListTile(
                      leading: Icon(
                        item.status == SyncStatus.success
                            ? Icons.check_circle
                            : item.status == SyncStatus.failed
                                ? Icons.error
                                : Icons.warning,
                        color: item.status == SyncStatus.success
                            ? Colors.green
                            : item.status == SyncStatus.failed
                                ? Colors.red
                                : Colors.orange,
                      ),
                      title: Text(item.sourceName),
                      subtitle: Text(
                        '${item.toolsAdded} added, ${item.toolsUpdated} updated\n'
                        '${_formatDate(item.startedAt)}',
                      ),
                      trailing: item.errorMessage != null
                          ? IconButton(
                              icon: const Icon(Icons.info_outline),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Error Details'),
                                    content: Text(item.errorMessage!),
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
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Text('Error: $error'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getSourceName(SyncSource source) {
    switch (source) {
      case SyncSource.aitoolsApi:
        return 'AI Tools API';
      case SyncSource.aitoolsScraper:
        return 'AI Tools (Scraper)';
      case SyncSource.futuretoolsScraper:
        return 'FutureTools.io';
      case SyncSource.github:
        return 'GitHub (Awesome Lists)';
      case SyncSource.openai:
        return 'OpenAI';
      case SyncSource.huggingface:
        return 'Hugging Face';
      case SyncSource.rapidapi:
        return 'RapidAPI';
    }
  }

  String _getSourceDescription(SyncSource source) {
    switch (source) {
      case SyncSource.aitoolsApi:
        return 'Fetch from ai.tools API endpoint';
      case SyncSource.aitoolsScraper:
        return 'Scrape ai.tools website';
      case SyncSource.futuretoolsScraper:
        return 'Scrape futuretools.io website';
      case SyncSource.github:
        return 'Parse awesome-ai-tools repository';
      case SyncSource.openai:
        return 'Fetch OpenAI tools (requires API key)';
      case SyncSource.huggingface:
        return 'Fetch Hugging Face spaces and models';
      case SyncSource.rapidapi:
        return 'Fetch from RapidAPI (requires API key)';
    }
  }

  String _formatDate(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
