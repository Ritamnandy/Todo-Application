import 'package:material_ui/material_ui.dart';
import 'package:client/app/theme/app_colors.dart';
import 'package:client/app/theme/app_text_styles.dart';
import 'package:client/features/todos/models/todo_model.dart';

/// Color mapping for todo priorities.
Color priorityColor(TodoPriority priority, BuildContext context) {
  final colorScheme = Theme.of(context).colorScheme;
  switch (priority) {
    case TodoPriority.high:
      return AppColors.error;
    case TodoPriority.medium:
      return AppColors.warning;
    case TodoPriority.low:
      return colorScheme.primary;
  }
}

/// Chip displaying a todo priority.
class PriorityChip extends StatelessWidget {
  const PriorityChip({super.key, required this.priority, this.small = false});

  final TodoPriority priority;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final color = priorityColor(priority, context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 6 : 8,
        vertical: small ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        priority.label,
        style: AppTextStyles.labelSmall(context)
            .copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Chip displaying a todo status.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final TodoStatus status;

  @override
  Widget build(BuildContext context) {
    // final colorScheme = Theme.of(context).colorScheme;
    final Color color;
    switch (status) {
      case TodoStatus.completed:
        color = AppColors.success;
      case TodoStatus.inProgress:
        color = AppColors.primary;
      case TodoStatus.pending:
        color = AppColors.warning;
      case TodoStatus.cancelled:
        color = Theme.of(context).colorScheme.onSurfaceVariant;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        status.label,
        style: AppTextStyles.labelSmall(context)
            .copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
