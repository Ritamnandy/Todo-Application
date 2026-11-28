import 'package:flutter/foundation.dart';
import 'package:client/core/utils/date_utils.dart';
import 'package:client/features/todos/models/todo_model.dart';
import 'package:client/features/todos/services/todo_service.dart';

/// Dashboard statistics computed from the todo list.
class DashboardStats {
  const DashboardStats({
    required this.total,
    required this.completed,
    required this.pending,
    required this.overdue,
    required this.today,
    required this.upcoming,
  });

  final int total;
  final int completed;
  final int pending;
  final int overdue;
  final int today;
  final int upcoming;

  factory DashboardStats.empty() => const DashboardStats(
    total: 0,
    completed: 0,
    pending: 0,
    overdue: 0,
    today: 0,
    upcoming: 0,
  );

  double get completionRate => total == 0 ? 0 : completed / total;
}

/// Home dashboard state and business logic.
class HomeProvider extends ChangeNotifier {
  HomeProvider({required this.todoService});

  final TodoService todoService;

  DashboardStats _stats = DashboardStats.empty();
  bool _isLoading = false;
  String? _error;

  DashboardStats get stats => _stats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Loads dashboard statistics computed from the latest todos.
  Future<void> loadDashboard() async {
    _setLoading(true);
    _error = null;
    try {
      final todos = await todoService.getTodos();
      _stats = DashboardStats(
        total: todos.length,
        completed: todos.where((t) => t.isCompleted).length,
        pending: todos.where((t) => t.status == TodoStatus.pending).length,
        overdue: todos.where((t) => t.isOverdue).length,
        today: todos.where((t) => t.isDueToday).length,
        upcoming: todos.where((t) {
          if (t.isCompleted || t.dueDate == null) return false;
          return !AppDateUtils.isToday(t.dueDate!) &&
              t.dueDate!.isAfter(DateTime.now());
        }).length,
      );
    } catch (_) {
      _error = 'Failed to load dashboard statistics.';
    } finally {
      _setLoading(false);
    }
  }
}
