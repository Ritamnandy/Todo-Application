import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:client/app/theme/app_text_styles.dart';
import 'package:client/core/widgets/app_button.dart';
import 'package:client/core/widgets/app_text_field.dart';
import 'package:client/core/widgets/app_empty_state.dart';
import 'package:client/core/widgets/app_error_state.dart';
import 'package:client/features/todos/providers/todo_provider.dart';
import 'package:client/features/todos/widgets/todo_item.dart';
import 'package:provider/provider.dart';

/// Todo list screen with search, status/priority filters, sorting and pull
/// to refresh.
class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final _searchController = TextEditingController();
  String? _statusFilter;
  String? _priorityFilter;
  String? _sortBy;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TodoProvider>().loadTodos();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    await context.read<TodoProvider>().loadTodos(force: true);
  }

  void _applyFilters() {
    final provider = context.read<TodoProvider>();
    provider.setFilters(
      status: _statusFilter,
      priority: _priorityFilter,
      search: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
      sort: _sortBy,
    );
    provider.loadTodos();
  }

  void _clearFilters() {
    setState(() {
      _statusFilter = null;
      _priorityFilter = null;
      _sortBy = null;
      _searchController.clear();
    });
    final provider = context.read<TodoProvider>();
    provider.clearFilters();
    provider.loadTodos();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TodoProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterBottomSheet(context),
          ),
        ],
      ),
      body: Material(
        color: Theme.of(context).colorScheme.surface,
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: AppTextField(
                    controller: _searchController,
                    label: 'Search tasks',
                    hint: 'Search by title or description',
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _applyFilters(),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _applyFilters();
                            },
                          )
                        : null,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _FilterChip(
                        label: 'All',
                        selected:
                            _statusFilter == null && _priorityFilter == null,
                        onSelected: (_) => _clearFilters(),
                      ),
                      _FilterChip(
                        label: 'Pending',
                        selected: _statusFilter == 'pending',
                        onSelected: (_) {
                          setState(() => _statusFilter = 'pending');
                          _applyFilters();
                        },
                      ),
                      _FilterChip(
                        label: 'In Progress',
                        selected: _statusFilter == 'in_progress',
                        onSelected: (_) {
                          setState(() => _statusFilter = 'in_progress');
                          _applyFilters();
                        },
                      ),
                      _FilterChip(
                        label: 'Completed',
                        selected: _statusFilter == 'completed',
                        onSelected: (_) {
                          setState(() => _statusFilter = 'completed');
                          _applyFilters();
                        },
                      ),
                      _FilterChip(
                        label: 'Low',
                        selected: _priorityFilter == 'low',
                        onSelected: (_) {
                          setState(() => _priorityFilter = 'low');
                          _applyFilters();
                        },
                      ),
                      _FilterChip(
                        label: 'Medium',
                        selected: _priorityFilter == 'medium',
                        onSelected: (_) {
                          setState(() => _priorityFilter = 'medium');
                          _applyFilters();
                        },
                      ),
                      _FilterChip(
                        label: 'High',
                        selected: _priorityFilter == 'high',
                        onSelected: (_) {
                          setState(() => _priorityFilter = 'high');
                          _applyFilters();
                        },
                      ),
                    ],
                  ),
                ),
              ),
              _buildBody(context, provider),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/todos/create'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(BuildContext context, TodoProvider provider) {
    if (provider.status == TodoListStatus.loading && provider.todos.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: SizedBox.square(
            dimension: 32,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
        ),
      );
    }
    if (provider.status == TodoListStatus.error) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: AppErrorState(
          message: provider.error ?? 'Failed to load tasks.',
          onRetry: () => provider.loadTodos(force: true),
        ),
      );
    }
    final items = provider.filteredTodos;
    if (items.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: AppEmptyState(
            icon: Icons.task_alt,
            title: 'No tasks found',
            subtitle: 'Create your first task to get started.',
            action: AppButton(
              text: 'Add Task',
              onPressed: () => context.push('/todos/create'),
              variant: AppButtonVariant.outlined,
              fullWidth: true,
            ),
          ),
        ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (_, index) => TodoItem(todo: items[index]),
          childCount: items.length,
        ),
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: MediaQuery.of(context).viewInsets,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Sort by', style: AppTextStyles.labelMedium(context)),
              const SizedBox(height: 12),
              _SortDropdown(
                value: _sortBy,
                items: const {
                  'none': 'Default',
                  'dueDate': 'Due date',
                  'priority': 'Priority',
                },
                onChanged: (value) {
                  setState(() => _sortBy = value);
                  _applyFilters();
                  Navigator.pop(sheetContext);
                },
              ),
              const SizedBox(height: 24),
              AppButton(
                text: 'Apply',
                onPressed: () => Navigator.pop(sheetContext),
                fullWidth: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Simple choice chip for filters.
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: onSelected,
        selectedColor: colorScheme.primary.withOpacity(0.15),
        checkmarkColor: colorScheme.primary,
        labelStyle: TextStyle(
          color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        ),
        side: BorderSide(
          color: selected ? colorScheme.primary : colorScheme.outlineVariant,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}

/// Sort dropdown shown in the filter bottom sheet.
class _SortDropdown extends StatelessWidget {
  const _SortDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String? value;
  final Map<String, String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      items: items.entries
          .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
          .toList(),
      initialValue: value,
      onChanged: onChanged,
    );
  }
}
