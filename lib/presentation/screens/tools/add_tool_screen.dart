import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/validators.dart';
import '../../providers/tool_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/navigation_actions.dart';
import '../../../data/models/ai_model_model.dart';
import '../../../data/models/pros_cons_model.dart';

class AddToolScreen extends ConsumerStatefulWidget {
  final int? categoryId;
  final int? toolId;

  const AddToolScreen({
    super.key,
    this.categoryId,
    this.toolId,
  });

  @override
  ConsumerState<AddToolScreen> createState() => _AddToolScreenState();
}

class _AddToolScreenState extends ConsumerState<AddToolScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _urlController = TextEditingController();
  final _summaryController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  final List<AIModelModel> _models = [];
  final List<ProsConsModel> _pros = [];
  final List<ProsConsModel> _cons = [];
  
  List<int> _selectedCategoryIds = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.categoryId != null) {
      _selectedCategoryIds = [widget.categoryId!];
    }
    if (widget.toolId != null) {
      _loadTool();
    }
  }

  Future<void> _loadTool() async {
    if (widget.toolId == null) return;
    
    setState(() => _isLoading = true);
    final toolAsync = ref.read(toolProvider(widget.toolId!));
    final tool = await toolAsync.value;
    
    if (tool != null) {
      _nameController.text = tool.name;
      _urlController.text = tool.officialWebsiteUrl;
      _summaryController.text = tool.summary ?? '';
      _descriptionController.text = tool.description ?? '';
      _selectedCategoryIds = tool.categoryIds.isNotEmpty ? tool.categoryIds : (tool.categoryId != null ? [tool.categoryId!] : []);
      _models.clear();
      _models.addAll(tool.models ?? []);
      _pros.clear();
      _pros.addAll(tool.prosCons?.where((pc) => pc.type == ProsConsType.pro).toList() ?? []);
      _cons.clear();
      _cons.addAll(tool.prosCons?.where((pc) => pc.type == ProsConsType.con).toList() ?? []);
    }
    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    _summaryController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveTool() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
    if (_selectedCategoryIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one category'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    try {
      final repository = ref.read(aiToolRepositoryProvider);
      final authService = ref.read(authServiceProvider);
      final userId = await authService.getCurrentUserId();

      // Validate URL format
      final url = _urlController.text.trim();
      if (url.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Website URL is required'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final allProsCons = [
        ..._pros.map((p) => ProsConsModel(
          toolId: 0,
          type: p.type,
          content: p.content,
        )),
        ..._cons.map((c) => ProsConsModel(
          toolId: 0,
          type: c.type,
          content: c.content,
        )),
      ];

      if (widget.toolId != null) {
        // Update existing tool
        final existingToolAsync = ref.read(toolProvider(widget.toolId!));
        final existingTool = await existingToolAsync.value;
        
        if (existingTool == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Tool not found'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }
        
        final success = await repository.updateTool(
          existingTool.copyWith(
            name: _nameController.text.trim(),
            categoryIds: _selectedCategoryIds,
            officialWebsiteUrl: url,
            summary: _summaryController.text.trim().isEmpty
                ? null
                : _summaryController.text.trim(),
            description: _descriptionController.text.trim().isEmpty
                ? null
                : _descriptionController.text.trim(),
            models: _models,
            prosCons: allProsCons,
          ),
        );
        
        if (!success) {
          throw Exception('Failed to update tool');
        }
      } else {
        // Create new tool
        await repository.createTool(
          name: _nameController.text.trim(),
          categoryIds: _selectedCategoryIds,
          officialWebsiteUrl: url,
          summary: _summaryController.text.trim().isEmpty
              ? null
              : _summaryController.text.trim(),
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          userId: userId,
          models: _models,
          prosCons: allProsCons,
        );
      }

      if (mounted) {
        ref.invalidate(toolsProvider(ToolFilter()));
        ref.invalidate(categoriesProvider);
        GoRouter.of(context).go('/home');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.toolId != null
                ? 'Tool updated successfully'
                : 'Tool added successfully'),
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
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  void _addModel() {
    showDialog(
      context: context,
      builder: (context) => _ModelDialog(
        onSave: (model) {
          setState(() {
            _models.add(model);
          });
        },
      ),
    );
  }

  void _addProsCons(ProsConsType type) {
    showDialog(
      context: context,
      builder: (context) => _ProsConsDialog(
        type: type,
        onSave: (content) {
          setState(() {
            if (type == ProsConsType.pro) {
              _pros.add(ProsConsModel(
                toolId: 0,
                type: ProsConsType.pro,
                content: content,
              ));
            } else {
              _cons.add(ProsConsModel(
                toolId: 0,
                type: ProsConsType.con,
                content: content,
              ));
            }
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.toolId != null ? 'Edit Tool' : 'Add Tool'),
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
                  labelText: 'Tool Name *',
                  hintText: 'e.g., ChatGPT',
                ),
                validator: (value) =>
                    Validators.validateRequired(value, 'Tool name'),
              ),
              const SizedBox(height: 16),
              categoriesAsync.when(
                data: (categories) {
                  if (categories.isEmpty) {
                    return const Text('No categories available. Please add a category first.');
                  }
                  
                  // Ensure selected categories are still valid
                  _selectedCategoryIds.removeWhere((id) => 
                    !categories.any((c) => c.id == id)
                  );
                  
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Categories *',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        constraints: const BoxConstraints(maxHeight: 200),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: categories.length,
                          itemBuilder: (context, index) {
                            final category = categories[index];
                            final isSelected = category.id != null && 
                                _selectedCategoryIds.contains(category.id);
                            return CheckboxListTile(
                              title: Text(category.name),
                              value: isSelected,
                              onChanged: (selected) {
                                setState(() {
                                  if (category.id != null) {
                                    if (selected == true) {
                                      _selectedCategoryIds.add(category.id!);
                                    } else {
                                      _selectedCategoryIds.remove(category.id!);
                                    }
                                  }
                                });
                              },
                            );
                          },
                        ),
                      ),
                      if (_selectedCategoryIds.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            'Please select at least one category',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  );
                },
                loading: () => const CircularProgressIndicator(),
                error: (error, stack) => Column(
                  children: [
                    Text('Error loading categories: $error'),
                    ElevatedButton(
                      onPressed: () {
                        ref.refresh(categoriesProvider);
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _urlController,
                decoration: const InputDecoration(
                  labelText: 'Official Website URL *',
                  hintText: 'https://example.com',
                ),
                keyboardType: TextInputType.url,
                validator: Validators.validateUrl,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _summaryController,
                decoration: const InputDecoration(
                  labelText: 'Summary',
                  hintText: 'Brief summary of the tool',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Detailed description',
                ),
                maxLines: 5,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'AI Models',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: _addModel,
                  ),
                ],
              ),
              ..._models.map((model) {
                return Card(
                  child: ListTile(
                    title: Text(model.modelName),
                    subtitle: model.modelVersion != null
                        ? Text('Version: ${model.modelVersion}')
                        : null,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        setState(() {
                          _models.remove(model);
                        });
                      },
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pros',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => _addProsCons(ProsConsType.pro),
                  ),
                ],
              ),
              ..._pros.map((pro) {
                return Card(
                  color: Colors.green.shade50,
                  child: ListTile(
                    title: Text(pro.content),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        setState(() {
                          _pros.remove(pro);
                        });
                      },
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Cons',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => _addProsCons(ProsConsType.con),
                  ),
                ],
              ),
              ..._cons.map((con) {
                return Card(
                  color: Colors.red.shade50,
                  child: ListTile(
                    title: Text(con.content),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        setState(() {
                          _cons.remove(con);
                        });
                      },
                    ),
                  ),
                );
              }),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveTool,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(widget.toolId != null ? 'Update Tool' : 'Save Tool'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModelDialog extends StatefulWidget {
  final Function(AIModelModel) onSave;

  const _ModelDialog({required this.onSave});

  @override
  State<_ModelDialog> createState() => _ModelDialogState();
}

class _ModelDialogState extends State<_ModelDialog> {
  final _nameController = TextEditingController();
  final _versionController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _versionController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add AI Model'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Model Name *'),
          ),
          TextField(
            controller: _versionController,
            decoration: const InputDecoration(labelText: 'Version'),
          ),
          TextField(
            controller: _descriptionController,
            decoration: const InputDecoration(labelText: 'Description'),
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_nameController.text.trim().isNotEmpty) {
              widget.onSave(AIModelModel(
                toolId: 0,
                modelName: _nameController.text.trim(),
                modelVersion: _versionController.text.trim().isEmpty
                    ? null
                    : _versionController.text.trim(),
                description: _descriptionController.text.trim().isEmpty
                    ? null
                    : _descriptionController.text.trim(),
              ));
              Navigator.pop(context);
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}

class _ProsConsDialog extends StatefulWidget {
  final ProsConsType type;
  final Function(String) onSave;

  const _ProsConsDialog({
    required this.type,
    required this.onSave,
  });

  @override
  State<_ProsConsDialog> createState() => _ProsConsDialogState();
}

class _ProsConsDialogState extends State<_ProsConsDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add ${widget.type.name.toUpperCase()}'),
      content: TextField(
        controller: _controller,
        decoration: InputDecoration(
          labelText: 'Content',
          hintText: 'Enter ${widget.type.name}...',
        ),
        maxLines: 3,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_controller.text.trim().isNotEmpty) {
              widget.onSave(_controller.text.trim());
              Navigator.pop(context);
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}

