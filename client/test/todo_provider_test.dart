import 'package:flutter_test/flutter_test.dart';
import 'package:client/core/errors/app_exception.dart';
import 'package:client/features/todos/models/todo_model.dart';
import 'package:client/features/todos/providers/todo_provider.dart';

import 'fakes/fake_todo_service.dart';

Todo _makeTodo({
  String id = '1',
  String title = 'Task',
  TodoStatus status = TodoStatus.pending,
  TodoPriority priority = TodoPriority.medium,
  DateTime? dueDate,
  String? dueTime,
}) {
  return Todo(
    id: id,
    title: title,
    priority: priority,
    status: status,
    dueDate: dueDate,
    dueTime: dueTime,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
    userId: 'user-1',
  );
}

void main() {
  group('TodoProvider', () {
    late FakeTodoService service;
    late TodoProvider provider;

    setUp(() {
      service = FakeTodoService();
      provider = TodoProvider(todoService: service);
    });

    test('loadTodos success sets loaded state', () async {
      service.seed([_makeTodo()]);

      await provider.loadTodos();

      expect(provider.status, TodoListStatus.loaded);
      expect(provider.todos.length, 1);
      expect(provider.error, isNull);
    });

    test('loadTodos failure sets error state', () async {
      service.throwOnGetTodos = true;

      await provider.loadTodos();

      expect(provider.status, TodoListStatus.error);
      expect(provider.error, isNotNull);
      expect(provider.isLoading, isFalse);
    });

    test('createTodo adds todo to list', () async {
      await provider.createTodo(
        CreateTodoRequest(title: 'New task', priority: TodoPriority.high),
      );

      expect(provider.todos.length, 1);
      expect(provider.todos.first.title, 'New task');
      expect(provider.todos.first.priority, TodoPriority.high);
    });

    test('createTodo failure sets error', () async {
      service.createException = AppException(
        type: AppErrorType.server,
        message: 'Create failed',
      );

      await provider.createTodo(
        CreateTodoRequest(title: 'New task', priority: TodoPriority.low),
      );

      expect(provider.todos.isEmpty, isTrue);
      expect(provider.error, 'Create failed');
    });

    test('updateTodo replaces matching todo', () async {
      service.seed([_makeTodo(id: '1', title: 'Old')]);

      await provider.updateTodo('1', UpdateTodoRequest(title: 'New'));

      expect(provider.todos.first.title, 'New');
    });

    test('deleteTodo removes todo', () async {
      service.seed([_makeTodo(id: '1'), _makeTodo(id: '2')]);

      await provider.deleteTodo('1');

      expect(provider.todos.length, 1);
      expect(provider.todos.first.id, '2');
    });

    test('toggleTodo flips completion status', () async {
      service.seed([_makeTodo(id: '1', status: TodoStatus.pending)]);

      await provider.toggleTodo('1');

      expect(provider.todos.first.status, TodoStatus.completed);
      await provider.toggleTodo('1');
      expect(provider.todos.first.status, TodoStatus.pending);
    });

    test('filters by status', () {
      service.seed([
        _makeTodo(id: '1', status: TodoStatus.pending),
        _makeTodo(id: '2', status: TodoStatus.completed),
      ]);
      provider.setFilters(status: 'pending');

      expect(provider.filteredTodos.length, 1);
      expect(provider.filteredTodos.first.status, TodoStatus.pending);
    });

    test('filters by priority', () {
      service.seed([
        _makeTodo(id: '1', priority: TodoPriority.high),
        _makeTodo(id: '2', priority: TodoPriority.low),
      ]);
      provider.setFilters(priority: 'high');

      expect(provider.filteredTodos.length, 1);
      expect(provider.filteredTodos.first.priority, TodoPriority.high);
    });

    test('search filters by title', () {
      service.seed([
        _makeTodo(id: '1', title: 'Buy milk'),
        _makeTodo(id: '2', title: 'Walk dog'),
      ]);
      provider.setFilters(search: 'milk');

      expect(provider.filteredTodos.length, 1);
      expect(provider.filteredTodos.first.title, 'Buy milk');
    });

    test('sort by due date', () {
      final early = DateTime(2026, 1, 1);
      final late = DateTime(2026, 12, 31);
      service.seed([
        _makeTodo(id: '1', dueDate: late),
        _makeTodo(id: '2', dueDate: early),
      ]);
      provider.setFilters(sort: 'dueDate');

      expect(provider.filteredTodos.first.id, '2');
      expect(provider.filteredTodos.last.id, '1');
    });

    test('computed counts', () {
      service.seed([
        _makeTodo(id: '1', status: TodoStatus.completed),
        _makeTodo(id: '2', status: TodoStatus.pending),
        _makeTodo(id: '3', status: TodoStatus.inProgress),
      ]);

      expect(provider.totalCount, 3);
      expect(provider.completedCount, 1);
      expect(provider.pendingCount, 1);
      expect(provider.inProgressCount, 1);
    });

    test('ongoing todos excludes overdue tasks', () async {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final tomorrow = DateTime.now().add(const Duration(days: 1));

      service.seed([
        _makeTodo(id: '1', status: TodoStatus.pending, dueDate: yesterday),
        _makeTodo(
          id: '2',
          status: TodoStatus.inProgress,
          dueDate: DateTime.now(),
          dueTime: '00:00',
        ),
        _makeTodo(
          id: '3',
          status: TodoStatus.pending,
          dueDate: tomorrow,
          dueTime: '23:59',
        ),
      ]);
      await provider.loadTodos();

      expect(provider.ongoingTodos.map((todo) => todo.id), ['3']);
    });
  });
}
