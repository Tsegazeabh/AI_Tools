import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/validators.dart';
import '../../providers/category_provider.dart';
import '../../providers/tool_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/navigation_actions.dart';
import '../../../data/local/dao/tool_category_dao.dart';

class AddCategoryScreen extends ConsumerStatefulWidget {
  const AddCategoryScreen({super.key});

  @override
  ConsumerState<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends ConsumerState<AddCategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedIcon;
  List<int> _selectedToolIds = [];

  final List<String> _availableIcons = [
    'text',
    'image',
    'code',
    'video',
    'audio',
    'research',
    'productivity',
    'design',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveCategory() async {
    if (_formKey.currentState!.validate()) {
      try {
        final repository = ref.read(categoryRepositoryProvider);
        final authService = ref.read(authServiceProvider);
        final userId = await authService.getCurrentUserId();

        // Create the category
        final categoryId = await repository.createCategory(
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          iconName: _selectedIcon,
          userId: userId,
        );

        // Assign selected tools to the category
        if (_selectedToolIds.isNotEmpty && categoryId > 0) {
          final toolCategoryDao = ToolCategoryDao();
          for (final toolId in _selectedToolIds) {
            await toolCategoryDao.insert(toolId, categoryId);
          }
        }

        if (mounted) {
          ref.invalidate(categoriesProvider);
          ref.invalidate(toolsProvider(ToolFilter()));
          GoRouter.of(context).go('/home');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_selectedToolIds.isEmpty
                  ? 'Category added successfully'
                  : 'Category added with ${_selectedToolIds.length} tool(s)'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Category'),
        leading: NavigationActions.buildLeading(context),
        actions: NavigationActions.buildAppBarActions(context),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Category Name *',
                  hintText: 'e.g., Text Generation',
                ),
                validator: (value) =>
                    Validators.validateRequired(value, 'Category name'),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Brief description of this category',
                ),
                maxLines: 3,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              const Text('Icon (optional)'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableIcons.map((icon) {
                  final isSelected = _selectedIcon == icon;
                  return FilterChip(
                    label: Text(icon),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedIcon = selected ? icon : null;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              const Text(
                'AI Tools (optional)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Select tools to add to this category',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              Consumer(
                builder: (context, ref, child) {
                  final allToolsAsync = ref.watch(toolsProvider(ToolFilter()));
                  
                  return allToolsAsync.when(
                    data: (tools) {
                      if (tools.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text(
                            'No tools available. You can add tools later.',
                            style: TextStyle(fontStyle: FontStyle.italic),
                          ),
                        );
                      }

                      return Container(
                        constraints: const BoxConstraints(maxHeight: 400),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: tools.length,
                          itemBuilder: (context, index) {
                            final tool = tools[index];
                            final isSelected = tool.id != null && 
                                _selectedToolIds.contains(tool.id);
                            return CheckboxListTile(
                              title: Text(tool.name),
                              subtitle: tool.summary != null
                                  ? Text(
                                      tool.summary!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    )
                                  : null,
                              value: isSelected,
                              onChanged: (selected) {
                                setState(() {
                                  if (tool.id != null) {
                                    if (selected == true) {
                                      _selectedToolIds.add(tool.id!);
                                    } else {
                                      _selectedToolIds.remove(tool.id!);
                                    }
                                  }
                                });
                              },
                            );
                          },
                        ),
                      );
                    },
                    loading: () => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    error: (error, stack) => Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Text('Error loading tools: $error'),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: () {
                              ref.refresh(toolsProvider(ToolFilter()));
                            },
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveCategory,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Save Category'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

