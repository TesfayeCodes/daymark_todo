
import 'package:flutter/foundation.dart';

import '../models/todo.dart';

class TodoProvider extends ChangeNotifier {
  // Initial Todo items
  final List<Todo> _todos = [
    Todo(
      id: '1',
      title: 'Explore Flutter widgets',
    ),
    Todo(
      id: '2',
      title: 'Design the home screen',
      isCompleted: true,
    ),
    Todo(
      id: '3',
      title: 'Complete Todo app project',
    ),
  ];

  int _idCounter = 4;

  // Theme management
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  // Get all Todo items
  List<Todo> get todos => List.unmodifiable(_todos);

  // Find a Todo by ID
  Todo? getTodoById(String id) {
    try {
      return _todos.firstWhere((todo) => todo.id == id);
    } catch (_) {
      return null;
    }
  }

  // Count remaining Todo items
  int get remainingTasks =>
      _todos.where((todo) => !todo.isCompleted).length;

  // Count completed Todo items
  int get completedTasks =>
      _todos.where((todo) => todo.isCompleted).length;

  // Add a new Todo
  void addTodo(
      String title, {
        String? note,
        DateTime? dueDate,
      }) {
    if (title.trim().isEmpty) return;

    final newTodo = Todo(
      id: '${DateTime.now().microsecondsSinceEpoch}_${_idCounter++}',
      title: title.trim(),
      note: note?.trim().isEmpty ?? true ? null : note?.trim(),
      dueDate: dueDate,
    );

    _todos.insert(0, newTodo);

    notifyListeners();
  }

  // Toggle Todo completion status
  void toggleTodo(String id) {
    final index = _todos.indexWhere((todo) => todo.id == id);

    if (index == -1) return;

    final todo = _todos[index];

    _todos[index] = todo.copyWith(
      isCompleted: !todo.isCompleted,
    );

    notifyListeners();
  }

  // Update an existing Todo
  void updateTodo(
      String id,
      String newTitle, {
        String? note,
        DateTime? dueDate,
        bool clearNote = false,
        bool clearDueDate = false,
      }) {
    final index = _todos.indexWhere((todo) => todo.id == id);

    if (index == -1 || newTitle.trim().isEmpty) return;

    _todos[index] = _todos[index].copyWith(
      title: newTitle.trim(),
      note: note?.trim().isEmpty ?? true ? null : note?.trim(),
      dueDate: dueDate,
      clearNote: clearNote,
      clearDueDate: clearDueDate,
    );

    notifyListeners();
  }

  // Delete a Todo and return it for Undo
  Todo? deleteTodo(String id) {
    final index = _todos.indexWhere((todo) => todo.id == id);

    if (index == -1) return null;

    final deletedTodo = _todos.removeAt(index);

    notifyListeners();

    return deletedTodo;
  }

  // Restore a deleted Todo
  void restoreTodo(Todo todo) {
    if (_todos.any((item) => item.id == todo.id)) return;

    _todos.insert(0, todo);

    notifyListeners();
  }
}
