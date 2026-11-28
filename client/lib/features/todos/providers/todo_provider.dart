import 'package:flutter/foundation.dart';
import 'package:client/core/errors/app_exception.dart';
import 'package:client/core/utils/date_utils.dart';
import 'package:client/features/home/providers/home_provider.dart';
import 'package:client/features/todos/models/todo_model.dart';
import 'package:client/features/todos/services/todo_service.dart';

/// Lifecycle status of the todo list.
enum TodoListStatus { initial, loading, loaded, empty, error }

/// Todo state and business logic (CRUD, filtering, sorting).
class TodoProvider extends ChangeNotifier {
  TodoProvider({required this.todoService});

  final TodoService todoService;

  List<Todo> _todos = [];
  TodoListStatus _status = TodoListStatus.initial;
  String? _error;
  bool _isLoading = false;

  // Active filters
  String? _statusFilter;
  String? _priorityFilter;
  String? _searchQuery;
  String? _sortBy; // e.g. 'dueDate'

  // Getters
  List<Todo> get todos => _todos;
  List<Todo> get filteredTodos => _applyFilters(_todos);
  TodoListStatus get status => _status;
  String? get error => _error;
  bool get isLoading => _isLoading;

  int get totalCount => _todos.length;
  int get completedCount => _todos.where((t) => t.isCompleted).length;
  int get pendingCount =>
      _todos.where((t) => t.status == TodoStatus.pending).length;
  int get inProgressCount =>
      _todos.where((t) => t.status == TodoStatus.inProgress).length;
  List<Todo> get ongoingTodos => _todos
      .where(
        (t) =>
            !t.isOverdue &&
            (t.status == TodoStatus.pending ||
                t.status == TodoStatus.inProgress),
      )
      .toList(growable: false);
  int get overdueCount => _todos.where((t) => t.isOverdue).length;
  int get todayCount => _todos.where((t) => t.isDueToday).length;
  int get upcomingCount => _todos.where((t) {
    if (t.isCompleted || t.dueDate == null) return false;
    return !AppDateUtils.isToday(t.dueDate!) &&
        t.dueDate!.isAfter(DateTime.now());
  }).length;

  double get completionRate {
    if (_todos.isEmpty) return 0;
    return completedCount / _todos.length;
  }

  DashboardStats get dashboardStats => DashboardStats(
    total: totalCount,
    completed: completedCount,
    pending: pendingCount,
    overdue: overdueCount,
    today: todayCount,
    upcoming: upcomingCount,
  );

  String? get statusFilter => _statusFilter;
  String? get priorityFilter => _priorityFilter;
  String? get searchQuery => _searchQuery;
  String? get sortBy => _sortBy;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _error = message;
    if (message != null) _status = TodoListStatus.error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }

  List<Todo> _applyFilters(List<Todo> todos) {
    var result = todos;

    if (_statusFilter != null && _statusFilter!.isNotEmpty) {
      final target = TodoStatusExt.fromValue(_statusFilter!);
      result = result.where((t) => t.status == target).toList();
    }
    if (_priorityFilter != null && _priorityFilter!.isNotEmpty) {
      final target = TodoPriorityExt.fromValue(_priorityFilter!);
      result = result.where((t) => t.priority == target).toList();
    }
    if (_searchQuery != null && _searchQuery!.isNotEmpty) {
      final query = _searchQuery!.toLowerCase();
      result = result.where((t) {
        return t.title.toLowerCase().contains(query) ||
            (t.description ?? '').toLowerCase().contains(query);
      }).toList();
    }

    switch (_sortBy) {
      case 'dueDate':
        result.sort((a, b) {
          final aDate = a.dueDate ?? DateTime(9999, 12, 31);
          final bDate = b.dueDate ?? DateTime(9999, 12, 31);
          return aDate.compareTo(bDate);
        });
        break;
      case 'priority':
        result.sort((a, b) => a.priority.index.compareTo(b.priority.index));
        break;
      default:
        result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    return result;
  }

  /// Sets the active filters and refreshes the derived list.
  void setFilters({
    String? status,
    String? priority,
    String? search,
    String? sort,
  }) {
    _statusFilter = status;
    _priorityFilter = priority;
    _searchQuery = search;
    _sortBy = sort;
    notifyListeners();
  }

  void clearFilters() {
    _statusFilter = null;
    _priorityFilter = null;
    _searchQuery = null;
    _sortBy = null;
    notifyListeners();
  }

  /// Loads todos from the API and applies active filters locally.
  Future<void> loadTodos({bool force = false}) async {
    if (_isLoading && !force) return;
    _setLoading(true);
    _clearError();
    try {
      _todos = await todoService.getTodos(
        status: _statusFilter,
        priority: _priorityFilter,
        search: _searchQuery,
        sort: _sortBy,
      );
      _status = _todos.isEmpty ? TodoListStatus.empty : TodoListStatus.loaded;
    } on AppException catch (e) {
      _setError(e.message);
      _status = TodoListStatus.error;
    } catch (_) {
      _setError('Failed to load todos.');
      _status = TodoListStatus.error;
    } finally {
      _setLoading(false);
    }
  }

  /// Creates a new todo.
  Future<void> createTodo(CreateTodoRequest request) async {
    _setLoading(true);
    _clearError();
    try {
      final created = await todoService.createTodo(request);
      _todos.insert(0, created);
      _status = TodoListStatus.loaded;
      notifyListeners();
    } on AppException catch (e) {
      _setError(e.message);
    } catch (_) {
      _setError('Failed to create todo.');
    } finally {
      _setLoading(false);
    }
  }

  /// Updates an existing todo.
  Future<void> updateTodo(String id, UpdateTodoRequest request) async {
    _setLoading(true);
    _clearError();
    try {
      final updated = await todoService.updateTodo(id, request);
      _todos = _todos.map((t) => t.id == id ? updated : t).toList();
      notifyListeners();
    } on AppException catch (e) {
      _setError(e.message);
    } catch (_) {
      _setError('Failed to update todo.');
    } finally {
      _setLoading(false);
    }
  }

  /// Deletes a todo by id.
  Future<void> deleteTodo(String id) async {
    _setLoading(true);
    _clearError();
    try {
      await todoService.deleteTodo(id);
      _todos.removeWhere((t) => t.id == id);
      if (_todos.isEmpty) _status = TodoListStatus.empty;
      notifyListeners();
    } on AppException catch (e) {
      _setError(e.message);
    } catch (_) {
      _setError('Failed to delete todo.');
    } finally {
      _setLoading(false);
    }
  }

  /// Toggles the completion status of a todo.
  Future<void> toggleTodo(String id) async {
    final index = _todos.indexWhere((t) => t.id == id);
    if (index == -1) return;
    final current = _todos[index];

    // Optimistic update.
    final nextStatus = current.status == TodoStatus.completed
        ? TodoStatus.pending
        : TodoStatus.completed;
    _todos[index] = current.copyWith(
      status: nextStatus,
      updatedAt: DateTime.now(),
    );
    notifyListeners();

    try {
      await todoService.updateTodo(id, UpdateTodoRequest(status: nextStatus));
      // The list may have been reloaded, reordered, or edited while the
      // request was in flight. Resolve the item by id instead of reusing the
      // original index, which may now refer to a different todo.
      final currentIndex = _todos.indexWhere((todo) => todo.id == id);
      if (currentIndex != -1 && _todos[currentIndex].status == nextStatus) {
        _todos[currentIndex] = _todos[currentIndex].copyWith(
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      }
    } on AppException catch (e) {
      // Revert only if this optimistic value is still current. A newer user
      // action may have changed it while the request was in flight.
      final currentIndex = _todos.indexWhere((todo) => todo.id == id);
      if (currentIndex != -1 && _todos[currentIndex].status == nextStatus) {
        _todos[currentIndex] = current;
      }
      _setError(e.message);
    } catch (_) {
      final currentIndex = _todos.indexWhere((todo) => todo.id == id);
      if (currentIndex != -1 && _todos[currentIndex].status == nextStatus) {
        _todos[currentIndex] = current;
      }
      _setError('Failed to update todo.');
    }
  }

  /// Fetches a single todo by id, from the local list when available.
  Future<Todo?> getTodo(String id) async {
    final index = _todos.indexWhere((todo) => todo.id == id);
    final existing = index == -1 ? null : _todos[index];
    if (existing != null) return existing;
    try {
      final todo = await todoService.getTodo(id);
      return todo;
    } catch (_) {
      return null;
    }
  }
}
