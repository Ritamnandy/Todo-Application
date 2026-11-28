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

    test('parses the server dueAt timestamp', () {
      final parsedDueAt = DateTime.parse('2026-11-24T14:30:00.000Z').toLocal();

      final restored = Todo.fromJson({
        'id': 'server-todo',
        'title': 'Server task',
        'priority': 'medium',
        'status': 'cancelled',
        'dueAt': '2026-11-24T14:30:00.000Z',
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
        'userId': 'user-1',
      });

      expect(
        restored.dueDate,
        DateTime(parsedDueAt.year, parsedDueAt.month, parsedDueAt.day),
      );
      expect(
        restored.dueTime,
        '${parsedDueAt.hour.toString().padLeft(2, '0')}:${parsedDueAt.minute.toString().padLeft(2, '0')}',
      );
      expect(restored.status, TodoStatus.cancelled);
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
        clearDueTime: true,
      );
      expect(today.isDueToday, isTrue);

      final completedToday = today.copyWith(status: TodoStatus.completed);
      expect(completedToday.isDueToday, isTrue);

      final now = DateTime.now();
      final expiredAt = now.subtract(const Duration(minutes: 1));
      final expiredTime = todo.copyWith(
        dueDate: DateTime(now.year, now.month, now.day),
        dueTime:
            '${expiredAt.hour.toString().padLeft(2, '0')}:'
            '${expiredAt.minute.toString().padLeft(2, '0')}',
        status: TodoStatus.pending,
      );
      if (expiredAt.year == now.year &&
          expiredAt.month == now.month &&
          expiredAt.day == now.day) {
        expect(expiredTime.isDueToday, isFalse);
      }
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
      expect(
        json['dueAt'],
        DateTime(2026, 11, 24, 14, 30).toUtc().toIso8601String(),
      );
    });

    test('UpdateTodoRequest serializes only set fields', () {
      final request = UpdateTodoRequest(status: TodoStatus.completed);
      final json = request.toJson();
      expect(json, {'status': 'completed'});
    });

    test('UpdateTodoRequest can clear nullable server fields', () {
      final request = UpdateTodoRequest(
        clearDescription: true,
        clearDueAt: true,
      );

      expect(request.toJson(), {'description': null, 'dueAt': null});
    });
  });
}
