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
    final query = <String, dynamic>{};
    if (status != null) query['status'] = status;
    if (priority != null) query['priority'] = priority;
    if (search != null && search.isNotEmpty) query['search'] = search;
    if (sort != null) query['sort'] = sort;

    final response = await dioClient.get(
      ApiEndpoints.todos,
      queryParameters: query,
    );
    final list = response.data as List?;
    return (list ?? const [])
        .map((e) => Todo.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Fetches a single todo by id.
  Future<Todo> getTodo(String id) async {
    final response = await dioClient.get(ApiEndpoints.todoDetail(id));
    return Todo.fromJson(response.data as Map<String, dynamic>);
  }

  /// Creates a new todo.
  Future<Todo> createTodo(CreateTodoRequest request) async {
    final response = await dioClient.post(
      ApiEndpoints.todos,
      data: request.toJson(),
    );
    return Todo.fromJson(response.data as Map<String, dynamic>);
  }

  /// Partially updates a todo.
  Future<Todo> updateTodo(String id, UpdateTodoRequest request) async {
    final response = await dioClient.patch(
      ApiEndpoints.todoDetail(id),
      data: request.toJson(),
    );
    return Todo.fromJson(response.data as Map<String, dynamic>);
  }

  /// Deletes a todo by id.
  Future<void> deleteTodo(String id) async {
    await dioClient.delete(ApiEndpoints.todoDetail(id));
  }
}
