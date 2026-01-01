import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/tool_provider.dart';
import '../../providers/category_provider.dart';
import '../../widgets/navigation_actions.dart';
import '../../../data/models/pros_cons_model.dart';
import '../../../data/models/ai_model_model.dart';

class ComparisonScreen extends ConsumerStatefulWidget {
  final int? tool1Id;
  final int? tool2Id;

  const ComparisonScreen({
    super.key,
    this.tool1Id,
    this.tool2Id,
  });

  @override
  ConsumerState<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends ConsumerState<ComparisonScreen> {
  int? _selectedTool1Id;
  int? _selectedTool2Id;

  @override
  void initState() {
    super.initState();
    _selectedTool1Id = widget.tool1Id;
    _selectedTool2Id = widget.tool2Id;
  }

  @override
  Widget build(BuildContext context) {
    final tool1Async = _selectedTool1Id != null
        ? ref.watch(toolProvider(_selectedTool1Id!))
        : null;
    final tool2Async = _selectedTool2Id != null
        ? ref.watch(toolProvider(_selectedTool2Id!))
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare Tools'),
        leading: NavigationActions.buildLeading(context),
        actions: NavigationActions.buildAppBarActions(context),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildToolSelector(
                    context,
                    'Tool 1',
                    _selectedTool1Id,
                    (id) => setState(() => _selectedTool1Id = id),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildToolSelector(
                    context,
                    'Tool 2',
                    _selectedTool2Id,
                    (id) => setState(() => _selectedTool2Id = id),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_selectedTool1Id != null && _selectedTool2Id != null)
              _buildComparison(context, tool1Async, tool2Async)
            else
              const Center(
                child: Text('Please select two tools to compare'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolSelector(
    BuildContext context,
    String label,
    int? selectedId,
    Function(int?) onChanged,
  ) {
    final allToolsAsync = ref.watch(toolsProvider(ToolFilter()));

    return allToolsAsync.when(
      data: (tools) {
        return DropdownButtonFormField<int>(
          value: selectedId,
          decoration: InputDecoration(labelText: label),
          items: tools.map((tool) {
            return DropdownMenuItem<int>(
              value: tool.id,
              child: Text(tool.name),
            );
          }).toList(),
          onChanged: onChanged,
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (_, __) => const Text('Error'),
    );
  }

  Widget _buildComparison(
    BuildContext context,
    AsyncValue? tool1Async,
    AsyncValue? tool2Async,
  ) {
    return tool1Async!.when(
      data: (tool1) {
        return tool2Async!.when(
          data: (tool2) {
            if (tool1 == null || tool2 == null) {
              return const Text('Tool not found');
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildComparisonRow(
                  'Name',
                  tool1.name,
                  tool2.name,
                ),
                const Divider(),
                _buildComparisonRow(
                  'Category',
                  _getCategoryName(tool1.categoryId),
                  _getCategoryName(tool2.categoryId),
                ),
                const Divider(),
                _buildComparisonRow(
                  'Summary',
                  tool1.summary ?? 'N/A',
                  tool2.summary ?? 'N/A',
                ),
                const Divider(),
                _buildModelsComparison(tool1.models ?? [], tool2.models ?? []),
                const Divider(),
                _buildProsConsComparison(
                  tool1.prosCons ?? [],
                  tool2.prosCons ?? [],
                ),
              ],
            );
          },
          loading: () => const CircularProgressIndicator(),
          error: (_, __) => const Text('Error loading tool 2'),
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (_, __) => const Text('Error loading tool 1'),
    );
  }

  Widget _buildComparisonRow(String label, String value1, String value2) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(value1),
          ),
          Expanded(
            child: Text(value2),
          ),
        ],
      ),
    );
  }

  Widget _buildModelsComparison(
    List<AIModelModel> models1,
    List<AIModelModel> models2,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            width: 100,
            child: Text(
              'Models',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: models1.isEmpty
                  ? [const Text('N/A')]
                  : models1.map((m) => Text('• ${m.modelName}')).toList(),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: models2.isEmpty
                  ? [const Text('N/A')]
                  : models2.map((m) => Text('• ${m.modelName}')).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProsConsComparison(
    List<ProsConsModel> prosCons1,
    List<ProsConsModel> prosCons2,
  ) {
    final pros1 = prosCons1.where((pc) => pc.type == ProsConsType.pro).toList();
    final cons1 = prosCons1.where((pc) => pc.type == ProsConsType.con).toList();
    final pros2 = prosCons2.where((pc) => pc.type == ProsConsType.pro).toList();
    final cons2 = prosCons2.where((pc) => pc.type == ProsConsType.con).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pros',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: pros1.isEmpty
                    ? [const Text('N/A')]
                    : pros1.map((p) => Text('✓ ${p.content}')).toList(),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: pros2.isEmpty
                    ? [const Text('N/A')]
                    : pros2.map((p) => Text('✓ ${p.content}')).toList(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Cons',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: cons1.isEmpty
                    ? [const Text('N/A')]
                    : cons1.map((c) => Text('✗ ${c.content}')).toList(),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: cons2.isEmpty
                    ? [const Text('N/A')]
                    : cons2.map((c) => Text('✗ ${c.content}')).toList(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _getCategoryName(int categoryId) {
    final categoryAsync = ref.read(categoryProvider(categoryId));
    final category = categoryAsync.value;
    return category?.name ?? 'Unknown';
  }
}

