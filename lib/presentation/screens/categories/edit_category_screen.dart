import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/validators.dart';
import '../../providers/category_provider.dart';
import '../../providers/tool_provider.dart';
import '../../widgets/navigation_actions.dart';
import '../../../data/local/dao/tool_category_dao.dart';

class EditCategoryScreen extends ConsumerStatefulWidget {
  final int categoryId;

  const EditCategoryScreen({
    super.key,
    required this.categoryId,
  });

  @override
  ConsumerState<EditCategoryScreen> createState() => _EditCategoryScreenState();
}

class _EditCategoryScreenState extends ConsumerState<EditCategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedIcon;
  List<int> _selectedToolIds = [];
  bool _isLoading = true;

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
  void initState() {
    super.initState();
    _loadCategoryData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadCategoryData() async {
    try {
      final repository = ref.read(categoryRepositoryProvider);
      final category = await repository.getCategoryById(widget.categoryId);
      
      if (category != null && mounted) {
        setState(() {
          _nameController.text = category.name;
          _descriptionController.text = category.description ?? '';
          _selectedIcon = category.iconName;
        });
        
        // Load tools in this category
        final toolCategoryDao = ToolCategoryDao();
        _selectedToolIds = await toolCategoryDao.getToolIdsByCategoryId(widget.categoryId);
        
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading category: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _saveCategory() async {
    if (_formKey.currentState!.validate()) {
      try {
        final repository = ref.read(categoryRepositoryProvider);
        final category = await repository.getCategoryById(widget.categoryId);
        
        if (category == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Category not found'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }

        // Update category
        final updatedCategory = category.copyWith(
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          iconName: _selectedIcon,
        );

        final success = await repository.updateCategory(updatedCategory);
        
        if (!success) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Failed to update category'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }

        // Update tool-category relationships
        final toolCategoryDao = ToolCategoryDao();
        final currentToolIds = await toolCategoryDao.getToolIdsByCategoryId(widget.categoryId);
        
        // Remove tools that are no longer selected
        for (final toolId in currentToolIds) {
          if (!_selectedToolIds.contains(toolId)) {
            await toolCategoryDao.delete(toolId, widget.categoryId);
          }
        }
        
        // Add newly selected tools
        for (final toolId in _selectedToolIds) {
          if (!currentToolIds.contains(toolId)) {
            await toolCategoryDao.insert(toolId, widget.categoryId);
          }
        }

        if (mounted) {
          ref.invalidate(categoriesProvider);
          GoRouter.of(context).go('/admin/categories');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Category updated successfully'),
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
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Edit Category'),
          leading: NavigationActions.buildLeading(context),
          actions: NavigationActions.buildAppBarActions(context),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final allToolsAsync = ref.watch(toolsProvider(ToolFilter()));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Category'),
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
                'AI Tools in this Category',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Select tools to add to this category',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              allToolsAsync.when(
                data: (tools) {
                  if (tools.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text('No tools available'),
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
                        final isSelected = _selectedToolIds.contains(tool.id);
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
                              if (selected == true) {
                                if (tool.id != null) {
                                  _selectedToolIds.add(tool.id!);
                                }
                              } else {
                                _selectedToolIds.remove(tool.id);
                              }
                            });
                          },
                        );
                      },
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Text('Error: $error'),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveCategory,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

