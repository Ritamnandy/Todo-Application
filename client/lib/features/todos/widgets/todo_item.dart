import 'package:client/features/todos/models/todo_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:client/app/theme/app_colors.dart';
import 'package:client/app/theme/app_text_styles.dart';
import 'package:client/core/utils/date_utils.dart';
import 'package:client/core/widgets/animated_entrance.dart';
import 'package:client/core/widgets/app_card.dart';

import 'package:client/features/todos/providers/todo_provider.dart';
import 'package:client/features/todos/widgets/priority_chip.dart';
import 'package:provider/provider.dart';
import 'package:client/core/widgets/app_snackbar.dart';
import 'package:client/features/home/providers/home_provider.dart';

/// A single todo item displayed in lists.
class TodoItem extends StatelessWidget {
  const TodoItem({super.key, required this.todo});

  final Todo todo;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TodoProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final isOverdue = todo.isOverdue;

    return AnimatedEntrance(
      child: AppCard(
        color: colorScheme.surface,
        margin: const EdgeInsets.only(bottom: 12),
        onTap: () => context.push('/todos/${todo.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Checkbox(
                value: todo.isCompleted,
                onChanged: (_) async {
                  await provider.toggleTodo(todo.id);
                  if (context.mounted) {
                    await context.read<HomeProvider>().loadDashboard(
                      provider.todos,
                    );
                  }
                },
                activeColor: colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            todo.title,
                            style: AppTextStyles.bodyLarge(context).copyWith(
                              fontWeight: FontWeight.w600,
                              decoration: todo.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: todo.isCompleted
                                  ? colorScheme.onSurfaceVariant
                                  : colorScheme.onSurface,
                            ),
                          ),
                        ),
                        if (isOverdue)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Overdue',
                              style: AppTextStyles.labelSmall(context).copyWith(
                                color: AppColors.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusChip(status: todo.status),
                        PriorityChip(priority: todo.priority),
                        if (todo.dueDate != null)
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 180),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.event_outlined,
                                  size: 16,
                                  color: isOverdue
                                      ? AppColors.error
                                      : colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    '${AppDateUtils.formatDate(todo.dueDate!)}'
                                    '${todo.dueTime != null ? ' • ${todo.dueTime}' : ''}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.labelSmall(context)
                                        .copyWith(
                                          color: isOverdue
                                              ? AppColors.error
                                              : colorScheme.onSurfaceVariant,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) async {
                  if (value == 'open') {
                    context.push('/todos/${todo.id}');
                  } else if (value == 'delete') {
                    await _confirmDelete(context, provider);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'open', child: Text('View task')),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Delete task',
                      style: TextStyle(color: AppColors.error),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    TodoProvider provider,
  ) async {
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

    if (confirmed != true || !context.mounted) return;
    await provider.deleteTodo(todo.id);
    if (!context.mounted) return;
    if (provider.error == null) {
      await context.read<HomeProvider>().loadDashboard(provider.todos);
      if (context.mounted) {
        AppSnackBar.show(context, message: 'Task deleted');
      }
    } else {
      AppSnackBar.show(context, message: provider.error!, isError: true);
    }
  }
}
