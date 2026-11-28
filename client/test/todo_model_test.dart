import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:client/features/todos/models/todo_model.dart';

void main() {
  group('Todo model', () {
    final now = DateTime(2026, 11, 23, 12, 0, 0);

    final todo = Todo(
      id: '1',
      title: 'Buy milk',
      description: 'From the store',
      priority: TodoPriority.high,
      status: TodoStatus.pending,
      dueDate: now,
      dueTime: '09:00',
      createdAt: now,
      updatedAt: now,
      userId: 'user-1',
    );

    test('serializes to JSON and back', () {
      final json = todo.toJson();
      expect(json['id'], '1');
      expect(json['title'], 'Buy milk');
      expect(json['priority'], 'high');
      expect(json['status'], 'pending');
      expect(json['dueTime'], '09:00');

      final restored = Todo.fromJson(json);
      expect(restored.id, todo.id);
      expect(restored.title, todo.title);
      expect(restored.priority, TodoPriority.high);
      expect(restored.status, TodoStatus.pending);
      expect(restored.dueTime, '09:00');
      expect(restored.dueTimeOfDay, TimeOfDay(hour: 9, minute: 0));
    });

    test('copyWith updates fields', () {
      final updated = todo.copyWith(
        status: TodoStatus.completed,
        title: 'Buy milk',
      );
      expect(updated.status, TodoStatus.completed);
      expect(updated.title, 'Buy milk');
      expect(updated.id, todo.id);
    });

    test('isOverdue is true for past due incomplete task', () {
      final overdue = todo.copyWith(
        status: TodoStatus.pending,
        dueDate: DateTime(2020, 1, 1),
      );
      expect(overdue.isOverdue, isTrue);

      final completed = todo.copyWith(
        status: TodoStatus.completed,
        dueDate: DateTime(2020, 1, 1),
      );
      expect(completed.isOverdue, isFalse);

      final future = todo.copyWith(dueDate: DateTime(2030, 1, 1));
      expect(future.isOverdue, isFalse);
    });

    test('isDueToday', () {
      final today = todo.copyWith(
        dueDate: DateTime.now(),
        status: TodoStatus.pending,
      );
      expect(today.isDueToday, isTrue);

      final completedToday = today.copyWith(status: TodoStatus.completed);
      expect(completedToday.isDueToday, isFalse);
    });

    test('CreateTodoRequest serialization', () {
      final request = CreateTodoRequest(
        title: 'Task',
        description: 'Desc',
        priority: TodoPriority.low,
        dueDate: DateTime(2026, 11, 24),
        dueTime: const TimeOfDay(hour: 14, minute: 30),
      );
      final json = request.toJson();
      expect(json['title'], 'Task');
      expect(json['priority'], 'low');
      expect(json['dueDate'], '2026-11-24');
      expect(json['dueTime'], '14:30');
    });

    test('UpdateTodoRequest serializes only set fields', () {
      final request = UpdateTodoRequest(status: TodoStatus.completed);
      final json = request.toJson();
      expect(json, {'status': 'completed'});
    });
  });
}
