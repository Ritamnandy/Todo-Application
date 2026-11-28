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

/// Create todo screen.
class CreateTodoScreen extends StatefulWidget {
  const CreateTodoScreen({super.key});

  @override
  State<CreateTodoScreen> createState() => _CreateTodoScreenState();
}

class _CreateTodoScreenState extends State<CreateTodoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  TodoPriority _selectedPriority = TodoPriority.medium;
  DateTime? _dueDate;
  TimeOfDay? _dueTime;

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
    await provider.createTodo(
      CreateTodoRequest(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        priority: _selectedPriority,
        dueDate: _dueDate,
        dueTime: _dueTime,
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
    final isLoading = context.select((TodoProvider p) => p.isLoading);

    return Scaffold(
      appBar: AppBar(title: const Text('Create Task')),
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
              // Priority
              Row(
                children: [
                  Text('Priority', style: AppTextStyles.labelMedium(context)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<TodoPriority>(
                      initialValue: _selectedPriority,
                      isExpanded: true,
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
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Due date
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
                text: 'Create task',
                onPressed: _submit,
                isLoading: isLoading,
                fullWidth: true,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
