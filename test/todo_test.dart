import 'package:flutter_test/flutter_test.dart';
import 'package:haaac/models/todo_model.dart';
import 'package:haaac/view_models/todo_view_model.dart';

void main() {
  group('Todo Model Tests', () {
    test('Todo should be created with correct values', () {
      final todo = Todo(
        title: 'Test Task',
        description: 'Test Description',
        category: TodoCategory.Work,
      );

      expect(todo.title, 'Test Task');
      expect(todo.description, 'Test Description');
      expect(todo.category, TodoCategory.Work);
      expect(todo.isCompleted, false);
    });

    test('copyWith should create a new object with updated values', () {
      final todo = Todo(title: 'Original');
      final updatedTodo = todo.copyWith(title: 'Updated', isCompleted: true);

      expect(updatedTodo.title, 'Updated');
      expect(updatedTodo.isCompleted, true);
      expect(updatedTodo.id, todo.id);
    });
  });

  group('TodoViewModel Tests', () {
    // Note: In a real app, you'd mock the persistence layer
    test('Initial state should have no search query', () {
      final viewModel = TodoViewModel();
      expect(viewModel.todos.isEmpty, true);
    });
  });
}
