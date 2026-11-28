import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:client/app/theme/app_text_styles.dart';
import 'package:client/core/utils/date_utils.dart';
import 'package:client/core/widgets/app_snackbar.dart';
import 'package:client/features/todos/providers/todo_provider.dart';
import 'package:client/features/todos/models/todo_model.dart';
import 'package:client/features/todos/widgets/priority_chip.dart';

import 'package:provider/provider.dart';

/// Todo detail screen.
class TodoDetailScreen extends StatefulWidget {
  const TodoDetailScreen({super.key, required this.todoId});

  final String todoId;

  @override
  State<TodoDetailScreen> createState() => _TodoDetailScreenState();
}

class _TodoDetailScreenState extends State<TodoDetailScreen> {
  late Future<Todo?> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<TodoProvider>().getTodo(widget.todoId);
  }

  Future<void> _refresh() async {
    setState(() {
      _future = context.read<TodoProvider>().getTodo(widget.todoId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh),
        ],
      ),
      body: FutureBuilder<Todo?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || snapshot.data == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Failed to load task.'),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _refresh,
                    child: const Text('Try again'),
                  ),
                ],
              ),
            );
          }
          final todo = snapshot.data!;
          return _buildContent(context, todo);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/todos/${widget.todoId}/edit'),
        child: const Icon(Icons.edit),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Todo todo) {
    final colorScheme = Theme.of(context).colorScheme;
    final isCompleted = todo.isCompleted;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      todo.title,
                      style:
                          AppTextStyles.headlineMedium(
                            context,
                            fontWeight: FontWeight.bold,
                          ).copyWith(
                            decoration: isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        StatusChip(status: todo.status),
                        const SizedBox(width: 8),
                        PriorityChip(priority: todo.priority),
                      ],
                    ),
                  ],
                ),
              ),
              Checkbox(
                value: isCompleted,
                onChanged: (_) =>
                    context.read<TodoProvider>().toggleTodo(widget.todoId),
                activeColor: colorScheme.primary,
              ),
            ],
          ),
          if (todo.description != null && todo.description!.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Description', style: AppTextStyles.labelMedium(context)),
            const SizedBox(height: 8),
            Text(todo.description!, style: AppTextStyles.bodyMedium(context)),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _DetailIcon(
                  icon: Icons.event_outlined,
                  label: todo.dueDate != null
                      ? AppDateUtils.formatDateTime(todo.dueDate!)
                      : 'No due date',
                ),
              ),
              if (todo.dueTime != null) ...[
                const SizedBox(width: 16),
                Expanded(
                  child: _DetailIcon(
                    icon: Icons.access_time_outlined,
                    label: todo.dueTime!,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Text(
                'Created',
                style: AppTextStyles.labelSmall(context).copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Text(
                AppDateUtils.formatDateTime(todo.createdAt),
                style: AppTextStyles.bodySmall(context),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                'Last updated',
                style: AppTextStyles.labelSmall(context).copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Text(
                AppDateUtils.formatDateTime(todo.updatedAt),
                style: AppTextStyles.bodySmall(context),
              ),
            ],
          ),
          const SizedBox(height: 40),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete task'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colorScheme.error,
                    side: BorderSide(color: colorScheme.error),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => _confirmDelete(context, todo),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Todo todo) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete task'),
        content: Text('Delete "${todo.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      final provider = context.read<TodoProvider>();
      await provider.deleteTodo(widget.todoId);
      if (context.mounted) {
        if (provider.error == null) {
          AppSnackBar.show(context, message: 'Task deleted');
          context.pop();
        } else {
          AppSnackBar.show(context, message: provider.error!, isError: true);
        }
      }
    }
  }
}

/// Detail row icon + label.
class _DetailIcon extends StatelessWidget {
  const _DetailIcon({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.bodyMedium(context),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
