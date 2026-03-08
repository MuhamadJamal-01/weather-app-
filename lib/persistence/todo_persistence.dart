import 'package:hive_flutter/hive_flutter.dart';
import '../models/todo_model.dart';

class TodoPersistence {
  static const String _boxName = 'todos_box';

  Future<void> init() async {
    await Hive.initFlutter();
    // Register adapters if using type adapters, otherwise store as maps
    await Hive.openBox(_boxName);
  }

  List<Todo> getAllTodos() {
    final box = Hive.box(_boxName);
    return box.values.map((e) => Todo.fromMap(Map<String, dynamic>.from(e))).toList();
  }

  Future<void> saveTodo(Todo todo) async {
    final box = Hive.box(_boxName);
    await box.put(todo.id, todo.toMap());
  }

  Future<void> deleteTodo(String id) async {
    final box = Hive.box(_boxName);
    await box.delete(id);
  }

  Future<void> clearAll() async {
    final box = Hive.box(_boxName);
    await box.clear();
  }
}
