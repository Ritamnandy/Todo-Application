import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:client/app/theme/app_text_styles.dart';
import 'package:client/core/utils/date_utils.dart';
import 'package:client/core/utils/validators.dart';
import 'package:client/core/widgets/app_button.dart';
import 'package:client/core/widgets/app_text_field.dart';
import 'package:client/core/widgets/app_snackbar.dart';
import 'package:client/features/todos/models/todo_model.dart';
import 'package:client/features/todos/providers/todo_provider.dart';
import 'package:client/features/todos/widgets/priority_chip.dart';
import 'package:provider/provider.dart';

/// Edit todo screen.
class EditTodoScreen extends StatefulWidget {
  const EditTodoScreen({super.key, required this.todoId});

  final String todoId;

  @override
  State<EditTodoScreen> createState() => _EditTodoScreenState();
}

class _EditTodoScreenState extends State<EditTodoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  TodoPriority _selectedPriority = TodoPriority.medium;
  DateTime? _dueDate;
  TimeOfDay? _dueTime;
  late Future<void> _loadFuture;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _loadFuture = _loadTodo();
  }

  Future<void> _loadTodo() async {
    final provider = context.read<TodoProvider>();
    final todo = await provider.getTodo(widget.todoId);
    if (!mounted) return;
    if (todo == null) {
      AppSnackBar.show(context, message: 'Task not found', isError: true);
      context.pop();
      return;
    }
    setState(() {
      _titleController.text = todo.title;
      _descriptionController.text = todo.description ?? '';
      _selectedPriority = todo.priority;
      _dueDate = todo.dueDate;
      _dueTime = todo.dueTimeOfDay;
      _initialized = true;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _dueTime ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _dueTime = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<TodoProvider>();
    await provider.updateTodo(
      widget.todoId,
      UpdateTodoRequest(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        priority: _selectedPriority,
        dueDate: _dueDate,
        dueTime: _dueTime,
        clearDescription: _descriptionController.text.trim().isEmpty,
        clearDueAt: _dueDate == null,
      ),
    );

    if (!mounted) return;
    if (provider.error != null) {
      AppSnackBar.show(context, message: provider.error!, isError: true);
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _loadFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (!_initialized) {
          return const Scaffold(body: Center(child: Text('Task not found')));
        }
        return _buildForm(context);
      },
    );
  }

  Widget _buildForm(BuildContext context) {
    final isLoading = context.select((TodoProvider p) => p.isLoading);

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Task')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AppTextField(
                controller: _titleController,
                label: 'Title',
                hint: 'Finish project proposal',
                textInputAction: TextInputAction.next,
                validator: Validators.required,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _descriptionController,
                label: 'Description',
                hint: 'Add details about this task',
                maxLines: 3,
                minLines: 1,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Text('Priority', style: AppTextStyles.labelMedium(context)),
                  const Spacer(),
                  DropdownButtonFormField<TodoPriority>(
                    initialValue: _selectedPriority,
                    items: TodoPriority.values
                        .map(
                          (p) => DropdownMenuItem(
                            value: p,
                            child: Row(
                              children: [
                                PriorityChip(priority: p, small: true),
                                const SizedBox(width: 8),
                                Text(p.label),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedPriority = value);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today),
                      label: Text(
                        _dueDate != null
                            ? AppDateUtils.formatDate(_dueDate!)
                            : 'Due date',
                      ),
                      onPressed: _selectDate,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.access_time),
                      label: Text(
                        _dueTime != null
                            ? _dueTime!.format(context)
                            : 'Due time',
                      ),
                      onPressed: _selectTime,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              AppButton(
                text: 'Save changes',
                onPressed: _submit,
                isLoading: isLoading,
                fullWidth: true,
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete task'),
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  onPressed: () => _confirmDelete(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete task'),
        content: const Text('Are you sure you want to delete this task?'),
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
