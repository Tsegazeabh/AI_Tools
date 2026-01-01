import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/tool_provider.dart';
import '../../providers/search_suggestions_provider.dart';
import '../../widgets/tool_card.dart';
import '../../widgets/navigation_actions.dart';
import '../../../data/models/ai_tool_model.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  String _searchQuery = '';
  Timer? _debounceTimer;
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text;
    
    // Debounce the search query update
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _searchQuery = query;
          _showSuggestions = false; // Hide suggestions when search is performed
        });
      }
    });

    // Show suggestions if query is not empty
    if (mounted) {
      setState(() {
        _showSuggestions = query.isNotEmpty && query.length >= 2;
      });
    }
  }

  void _performSearch(String query) {
    _focusNode.unfocus();
    setState(() {
      _searchQuery = query;
      _showSuggestions = false;
    });
  }

  void _selectSuggestion(AIToolModel tool) {
    _searchController.text = tool.name;
    _focusNode.unfocus();
    setState(() {
      _searchQuery = tool.name;
      _showSuggestions = false;
    });
    // Navigate to tool detail
    if (tool.id != null) {
      GoRouter.of(context).go('/tools/${tool.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final filter = ToolFilter(searchQuery: _searchQuery.isEmpty ? null : _searchQuery);
    final toolsAsync = _searchQuery.isEmpty
        ? null
        : ref.watch(toolsProvider(filter));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        leading: NavigationActions.buildLeading(context, showBack: false),
        actions: NavigationActions.buildAppBarActions(context),
      ),
      body: GestureDetector(
        onTap: () {
          // Hide suggestions when tapping outside
          _focusNode.unfocus();
          setState(() {
            _showSuggestions = false;
          });
        },
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(
                    controller: _searchController,
                    focusNode: _focusNode,
                    decoration: InputDecoration(
                      labelText: 'Search AI Tools',
                      hintText: 'Enter tool name...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                _performSearch('');
                                setState(() {
                                  _showSuggestions = false;
                                });
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onSubmitted: _performSearch,
                    textInputAction: TextInputAction.search,
                    onTap: () {
                      if (_searchController.text.isNotEmpty && _searchController.text.length >= 2) {
                        setState(() {
                          _showSuggestions = true;
                        });
                      }
                    },
                  ),
                // Search suggestions dropdown
                if (_showSuggestions && _searchController.text.length >= 2)
                  Consumer(
                    builder: (context, ref, child) {
                      final suggestionsAsync = ref.watch(
                        searchSuggestionsProvider(_searchController.text),
                      );

                      return suggestionsAsync.when(
                        data: (suggestions) {
                          if (suggestions.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          return GestureDetector(
                            onTap: () {}, // Prevent tap from propagating to parent
                            child: Container(
                              margin: const EdgeInsets.only(top: 4),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              constraints: const BoxConstraints(maxHeight: 300),
                              child: ListView.separated(
                                shrinkWrap: true,
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                itemCount: suggestions.length,
                                separatorBuilder: (context, index) => const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  final tool = suggestions[index];
                                  return ListTile(
                                    dense: true,
                                    leading: const Icon(Icons.psychology, size: 20),
                                    title: Text(
                                      tool.name,
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                    subtitle: tool.summary != null
                                        ? Text(
                                            tool.summary!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontSize: 12),
                                          )
                                        : null,
                                    onTap: () => _selectSuggestion(tool),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                        loading: () => Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ),
                        error: (error, stack) => const SizedBox.shrink(),
                      );
                    },
                  ),
                ],
              ),
            ),
            Expanded(
            child: _searchQuery.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          'Search for AI Tools',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        const Text('Start typing to see suggestions'),
                      ],
                    ),
                  )
                : toolsAsync!.when(
                    data: (tools) {
                      if (tools.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.search_off,
                                  size: 64, color: Colors.grey),
                              const SizedBox(height: 16),
                              Text(
                                'No results found',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 8),
                              Text('No tools match "$_searchQuery"'),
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
                          const Icon(Icons.error_outline,
                              size: 64, color: Colors.red),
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
            ),
          ],
        ),
      ),
    );
  }
}

