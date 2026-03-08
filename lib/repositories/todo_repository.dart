import '../models/todo_model.dart';
import '../persistence/todo_persistence.dart';

abstract class ITodoRepository {
  Future<List<Todo>> getTodos();
  Future<void> saveTodo(Todo todo);
  Future<void> deleteTodo(String id);
}

class TodoRepository implements ITodoRepository {
  final TodoPersistence _persistence;

  TodoRepository(this._persistence);

  @override
  Future<List<Todo>> getTodos() async {
    return _persistence.getAllTodos();
  }

  @override
  Future<void> saveTodo(Todo todo) async {
    await _persistence.saveTodo(todo);
  }

  @override
  Future<void> deleteTodo(String id) async {
    await _persistence.deleteTodo(id);
  }
}
