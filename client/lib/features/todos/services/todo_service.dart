import 'package:client/core/errors/app_exception.dart';
import 'package:client/core/network/api_endpoints.dart';
import 'package:client/core/network/dio_client.dart';
import 'package:client/features/todos/models/todo_model.dart';

/// Todo API service. All todo CRUD communication happens here.
class TodoService {
  TodoService({required this.dioClient});

  final DioClient dioClient;

  /// Fetches todos with optional server-side filtering/search/sorting.
  Future<List<Todo>> getTodos({
    String? status,
    String? priority,
    String? search,
    String? sort,
  }) async {
    final response = await dioClient.get(ApiEndpoints.allTodos);
    final payload = _unwrap(response.data);
    if (payload is! List) {
      throw const AppException(
        type: AppErrorType.server,
        message: 'Invalid todo list response from server.',
      );
    }

    var todos = payload.map(_parseTodo).toList();
    if (status != null) {
      todos = todos.where((todo) => todo.status.value == status).toList();
    }
    if (priority != null) {
      todos = todos.where((todo) => todo.priority.value == priority).toList();
    }
    if (search != null && search.isNotEmpty) {
      final query = search.toLowerCase();
      todos = todos
          .where(
            (todo) =>
                todo.title.toLowerCase().contains(query) ||
                (todo.description ?? '').toLowerCase().contains(query),
          )
          .toList();
    }
    if (sort == 'dueDate') {
      todos.sort((a, b) {
        final aDate = a.dueDate ?? DateTime(9999);
        final bDate = b.dueDate ?? DateTime(9999);
        return aDate.compareTo(bDate);
      });
    } else if (sort == 'priority') {
      todos.sort((a, b) => a.priority.index.compareTo(b.priority.index));
    }
    return todos;
  }

  /// Fetches a todo from the server's authenticated all-todos endpoint.
  Future<Todo> getTodo(String id) async {
    final todos = await getTodos();
    return todos.firstWhere(
      (todo) => todo.id == id,
      orElse: () => throw const AppException(
        type: AppErrorType.server,
        message: 'Todo not found.',
      ),
    );
  }

  /// Creates a new todo.
  Future<Todo> createTodo(CreateTodoRequest request) async {
    final response = await dioClient.post(
      ApiEndpoints.todos,
      data: request.toJson(),
    );
    return _parseTodo(_unwrap(response.data));
  }

  /// Partially updates a todo.
  Future<Todo> updateTodo(String id, UpdateTodoRequest request) async {
    final response = await dioClient.patch(
      ApiEndpoints.todoDetail(id),
      data: request.toJson(),
    );
    return _parseTodo(_unwrap(response.data));
  }

  /// Deletes a todo by id.
  Future<void> deleteTodo(String id) async {
    await dioClient.delete(ApiEndpoints.todoDetail(id));
  }

  dynamic _unwrap(dynamic response) {
    if (response is Map && response.containsKey('data')) {
      return response['data'];
    }
    return response;
  }

  Todo _parseTodo(dynamic json) {
    if (json is! Map) {
      throw const AppException(
        type: AppErrorType.server,
        message: 'Invalid todo response from server.',
      );
    }
    return Todo.fromJson(json.cast<String, dynamic>());
  }
}
