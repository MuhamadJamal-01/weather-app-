import 'package:flutter/material.dart';
import '../models/todo_model.dart';
import '../repositories/todo_repository.dart';
import '../services/cloud_sync_service.dart';
import '../services/notification_service.dart';

enum TodoSortOption { Date, Priority }

class TodoViewModel extends ChangeNotifier {
  final TodoRepository _todoRepository;
  final NotificationService _notificationService;
  final CloudSyncService _cloudSync = CloudSyncService();

  List<Todo> _allTodos = [];
  String _searchQuery = '';
  TodoCategory? _filterCategory;
  bool? _filterCompleted;
  TodoSortOption _sortOption = TodoSortOption.Date;
  bool _isLoading = false;
  bool _isSyncing = false;

  TodoViewModel(this._todoRepository, this._notificationService);

  List<Todo> get todos {
    List<Todo> filtered = _allTodos.where((todo) {
      final matchesSearch = todo.title.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      final matchesCategory =
          _filterCategory == null || todo.category == _filterCategory;
      final matchesCompleted =
          _filterCompleted == null || todo.isCompleted == _filterCompleted;
      return matchesSearch && matchesCategory && matchesCompleted;
    }).toList();

    if (_sortOption == TodoSortOption.Priority) {
      filtered.sort((a, b) => b.priority.index.compareTo(a.priority.index));
    } else {
      filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return filtered;
  }

  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  TodoCategory? get filterCategory => _filterCategory;
  bool? get filterCompleted => _filterCompleted;
  TodoSortOption get sortOption => _sortOption;
  String get searchQuery => _searchQuery;

  Future<void> loadTodos() async {
    _isLoading = true;
    notifyListeners();
    _allTodos = await _todoRepository.getTodos();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTodo(Todo todo) async {
    _allTodos.add(todo);
    await _todoRepository.saveTodo(todo);

    _scheduleTodoNotifications(todo);

    notifyListeners();
  }

  Future<void> toggleTodoStatus(String id) async {
    final index = _allTodos.indexWhere((t) => t.id == id);
    if (index != -1) {
      final todo = _allTodos[index];
      todo.isCompleted = !todo.isCompleted;
      await _todoRepository.saveTodo(todo);

      if (todo.isCompleted) {
        _notificationService.cancelNotification(todo.id.hashCode);
        _notificationService.cancelNotification(
          todo.id.hashCode + 1,
        ); // Cancel reminder too
      } else {
        _scheduleTodoNotifications(todo);
      }

      notifyListeners();
    }
  }

  Future<void> deleteTodo(String id) async {
    _allTodos.removeWhere((t) => t.id == id);
    await _todoRepository.deleteTodo(id);
    _notificationService.cancelNotification(id.hashCode);
    _notificationService.cancelNotification(id.hashCode + 1);
    notifyListeners();
  }

  void _scheduleTodoNotifications(Todo todo) {
    if (todo.isCompleted) return;

    // Schedule main deadline notification
    if (todo.dueDate != null) {
      _notificationService.scheduleNotification(
        todo.id.hashCode,
        'Task Deadline',
        'Deadline reached for: ${todo.title}',
        todo.dueDate!,
      );
    }

    // Schedule custom reminder notification
    if (todo.reminderDateTime != null) {
      _notificationService.scheduleNotification(
        todo.id.hashCode + 1,
        'Task Reminder',
        'Don\'t forget: ${todo.title}',
        todo.reminderDateTime!,
      );
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilterCategory(TodoCategory? category) {
    _filterCategory = category;
    notifyListeners();
  }

  void setFilterCompleted(bool? completed) {
    _filterCompleted = completed;
    notifyListeners();
  }

  void setSortOption(TodoSortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  Future<void> syncWithCloud() async {
    _isSyncing = true;
    notifyListeners();

    try {
      await _cloudSync.syncTodos(_allTodos);
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> updateTodo(Todo updated) async {
    final index = _allTodos.indexWhere((t) => t.id == updated.id);
    if (index != -1) {
      // Cancel any existing notifications for the todo then reschedule
      _notificationService.cancelNotification(updated.id.hashCode);
      _notificationService.cancelNotification(updated.id.hashCode + 1);

      _allTodos[index] = updated;
      await _todoRepository.saveTodo(updated);

      _scheduleTodoNotifications(updated);
      notifyListeners();
    }
  }
}
