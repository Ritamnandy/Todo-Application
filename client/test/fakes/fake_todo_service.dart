import 'package:client/core/errors/app_exception.dart';
import 'package:client/core/network/dio_client.dart';
import 'package:client/features/todos/models/todo_model.dart';
import 'package:client/features/todos/services/todo_service.dart';

/// Fake implementation of [TodoService] for unit tests.
class FakeTodoService extends TodoService {
  FakeTodoService() : super(dioClient: DioClient(baseUrl: 'http://test.local'));

  final List<Todo> _todos = [];
  int _nextId = 1;

  AppException? getTodosException;
  AppException? createException;
  AppException? updateException;
  AppException? deleteException;
  AppException? getTodoException;

  bool throwOnGetTodos = false;

  @override
  Future<List<Todo>> getTodos({
    String? status,
    String? priority,
    String? search,
    String? sort,
  }) async {
    if (throwOnGetTodos) {
      throw getTodosException ??
          AppException(type: AppErrorType.server, message: 'Load failed');
    }
    var result = List.of(_todos);
    if (status != null) {
      final target = TodoStatusExt.fromValue(status);
      result = result.where((t) => t.status == target).toList();
    }
    if (priority != null) {
      final target = TodoPriorityExt.fromValue(priority);
      result = result.where((t) => t.priority == target).toList();
    }
    if (search != null && search.isNotEmpty) {
      final q = search.toLowerCase();
      result = result
          .where(
            (t) =>
                t.title.toLowerCase().contains(q) ||
                (t.description ?? '').toLowerCase().contains(q),
          )
          .toList();
    }
    return result;
  }

  @override
  Future<Todo> getTodo(String id) async {
    if (getTodoException != null) throw getTodoException!;
    return _todos.firstWhere(
      (t) => t.id == id,
      orElse: () =>
          throw AppException(type: AppErrorType.server, message: 'Not found'),
    );
  }

  @override
  Future<Todo> createTodo(CreateTodoRequest request) async {
    if (createException != null) throw createException!;
    final dueTime = request.dueTime;
    final todo = Todo(
      id: (_nextId++).toString(),
      title: request.title,
      description: request.description,
      priority: request.priority,
      status: TodoStatus.pending,
      dueDate: request.dueDate,
      dueTime: dueTime == null
          ? null
          : '${dueTime.hour.toString().padLeft(2, '0')}:${dueTime.minute.toString().padLeft(2, '0')}',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      userId: 'user-1',
    );
    _todos.add(todo);
    return todo;
  }

  @override
  Future<Todo> updateTodo(String id, UpdateTodoRequest request) async {
    if (updateException != null) throw updateException!;
    final index = _todos.indexWhere((t) => t.id == id);
    if (index == -1) {
      throw AppException(type: AppErrorType.server, message: 'Not found');
    }
    final dueTime = request.dueTime;
    final current = _todos[index];
    final updated = Todo(
      id: current.id,
      title: request.title ?? current.title,
      description: request.clearDescription
          ? null
          : request.description ?? current.description,
      priority: request.priority ?? current.priority,
      status: request.status ?? current.status,
      dueDate: request.clearDueAt ? null : request.dueDate ?? current.dueDate,
      dueTime: request.clearDueAt
          ? null
          : dueTime == null
          ? current.dueTime
          : '${dueTime.hour.toString().padLeft(2, '0')}:${dueTime.minute.toString().padLeft(2, '0')}',
      updatedAt: DateTime.now(),
      createdAt: current.createdAt,
      userId: current.userId,
    );
    _todos[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteTodo(String id) async {
    if (deleteException != null) throw deleteException!;
    _todos.removeWhere((t) => t.id == id);
  }

  void seed(List<Todo> todos) {
    _todos.clear();
    _todos.addAll(todos);
    _nextId = todos.length + 1;
  }
}
