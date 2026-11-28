import 'package:client/core/utils/date_utils.dart';
import 'package:material_ui/material_ui.dart';

/// Priority of a todo item.
enum TodoPriority { low, medium, high }

extension TodoPriorityExt on TodoPriority {
  String get value => ['low', 'medium', 'high'][index];
  String get label => ['Low', 'Medium', 'High'][index];

  static TodoPriority fromValue(String value) {
    switch (value) {
      case 'low':
        return TodoPriority.low;
      case 'medium':
        return TodoPriority.medium;
      case 'high':
      default:
        return TodoPriority.high;
    }
  }
}

/// Status of a todo item.
enum TodoStatus { pending, inProgress, completed, cancelled }

extension TodoStatusExt on TodoStatus {
  String get value =>
      ['pending', 'in_progress', 'completed', 'cancelled'][index];
  String get label =>
      ['Pending', 'In Progress', 'Completed', 'Cancelled'][index];

  static TodoStatus fromValue(String value) {
    switch (value) {
      case 'in_progress':
        return TodoStatus.inProgress;
      case 'completed':
        return TodoStatus.completed;
      case 'cancelled':
        return TodoStatus.cancelled;
      case 'pending':
      default:
        return TodoStatus.pending;
    }
  }
}

/// A todo item.
class Todo {
  const Todo({
    required this.id,
    required this.title,
    this.description,
    required this.priority,
    required this.status,
    this.dueDate,
    this.dueTime,
    required this.createdAt,
    required this.updatedAt,
    required this.userId,
  });

  final String id;
  final String title;
  final String? description;
  final TodoPriority priority;
  final TodoStatus status;
  final DateTime? dueDate;
  final String? dueTime; // "HH:mm"
  final DateTime createdAt;
  final DateTime updatedAt;
  final String userId;

  bool get isCompleted => status == TodoStatus.completed;

  /// True when the due date or due time has passed and the task is not completed.
  bool get isOverdue {
    if (dueDate == null || isCompleted) return false;
    if (AppDateUtils.isOverdue(dueDate, isCompleted)) return true;
    if (!AppDateUtils.isToday(dueDate!)) return false;

    final time = dueTimeOfDay;
    if (time == null) return false;

    final deadline = DateTime(
      dueDate!.year,
      dueDate!.month,
      dueDate!.day,
      time.hour,
      time.minute,
    );
    return DateTime.now().isAfter(deadline);
  }

  /// True when the task is due today.
  bool get isDueToday {
    if (dueDate == null) return false;
    if (!AppDateUtils.isToday(dueDate!)) return false;

    final time = dueTimeOfDay;
    if (time == null) return true;

    final now = DateTime.now();
    final deadline = DateTime(
      dueDate!.year,
      dueDate!.month,
      dueDate!.day,
      time.hour,
      time.minute,
    );
    return !now.isAfter(deadline);
  }

  /// Parses the stored "HH:mm" due time into a [TimeOfDay].
  TimeOfDay? get dueTimeOfDay {
    if (dueTime == null) return null;
    final parts = dueTime!.split(':');
    if (parts.length != 2) return null;
    return TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 0,
      minute: int.tryParse(parts[1]) ?? 0,
    );
  }

  factory Todo.fromJson(Map<String, dynamic> json) {
    final dueAt = json['dueAt'] is String
        ? DateTime.tryParse(json['dueAt'] as String)?.toLocal()
        : null;
    final dueTime =
        json['dueTime'] as String? ??
        (dueAt == null
            ? null
            : '${dueAt.hour.toString().padLeft(2, '0')}:'
                  '${dueAt.minute.toString().padLeft(2, '0')}');
    return Todo(
      id: (json['id'] ?? json['_id'] ?? '') as String,
      title: (json['title'] ?? '') as String,
      description: json['description'] as String?,
      priority: TodoPriorityExt.fromValue(
        (json['priority'] ?? 'low') as String,
      ),
      status: TodoStatusExt.fromValue((json['status'] ?? 'pending') as String),
      dueDate: dueAt == null
          ? AppDateUtils.parseDate(json['dueDate'] as String?)
          : DateTime(dueAt.year, dueAt.month, dueAt.day),
      dueTime: dueTime,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      userId: (json['userId'] ?? '') as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'priority': priority.value,
      'status': status.value,
      'dueDate': AppDateUtils.formatDateIso(dueDate),
      'dueTime': dueTime,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'userId': userId,
    };
  }

  static String? _dueAtIso(DateTime? date, TimeOfDay? time) {
    if (date == null) return null;
    return DateTime(
      date.year,
      date.month,
      date.day,
      time?.hour ?? 0,
      time?.minute ?? 0,
    ).toUtc().toIso8601String();
  }

  Todo copyWith({
    String? id,
    String? title,
    String? description,
    TodoPriority? priority,
    TodoStatus? status,
    DateTime? dueDate,
    String? dueTime,
    bool clearDueTime = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? userId,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      dueTime: clearDueTime ? null : dueTime ?? this.dueTime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userId: userId ?? this.userId,
    );
  }

  @override
  String toString() => 'Todo(id: $id, title: $title, status: $status)';
}

/// Request to create a new todo.
class CreateTodoRequest {
  const CreateTodoRequest({
    required this.title,
    this.description,
    required this.priority,
    this.dueDate,
    this.dueTime,
  });

  final String title;
  final String? description;
  final TodoPriority priority;
  final DateTime? dueDate;
  final TimeOfDay? dueTime;

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      if (description != null) 'description': description,
      'priority': priority.value,
      if (dueDate != null) 'dueAt': Todo._dueAtIso(dueDate, dueTime),
    };
  }
}

/// Request to update an existing todo (all fields optional).
class UpdateTodoRequest {
  const UpdateTodoRequest({
    this.title,
    this.description,
    this.priority,
    this.status,
    this.dueDate,
    this.dueTime,
    this.clearDescription = false,
    this.clearDueAt = false,
  });

  final String? title;
  final String? description;
  final TodoPriority? priority;
  final TodoStatus? status;
  final DateTime? dueDate;
  final TimeOfDay? dueTime;
  final bool clearDescription;
  final bool clearDueAt;

  Map<String, dynamic> toJson() {
    return {
      if (title != null) 'title': title,
      if (clearDescription)
        'description': null
      else if (description != null)
        'description': description,
      if (priority != null) 'priority': priority!.value,
      if (status != null) 'status': status!.value,
      if (clearDueAt)
        'dueAt': null
      else if (dueDate != null)
        'dueAt': Todo._dueAtIso(dueDate, dueTime),
    };
  }
}
