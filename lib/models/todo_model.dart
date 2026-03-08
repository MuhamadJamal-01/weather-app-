import 'package:uuid/uuid.dart';

enum TodoCategory { General, Work, Study, Personal }
enum TodoPriority { Low, Medium, High }

class Todo {
  final String id;
  String title;
  String description;
  bool isCompleted;
  TodoCategory category;
  TodoPriority priority;
  DateTime? dueDate;
  DateTime? reminderDateTime;
  DateTime createdAt;

  Todo({
    String? id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    this.category = TodoCategory.General,
    this.priority = TodoPriority.Low,
    this.dueDate,
    this.reminderDateTime,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Todo copyWith({
    String? title,
    String? description,
    bool? isCompleted,
    TodoCategory? category,
    TodoPriority? priority,
    DateTime? dueDate,
    DateTime? reminderDateTime,
  }) {
    return Todo(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      reminderDateTime: reminderDateTime ?? this.reminderDateTime,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted ? 1 : 0,
      'category': category.index,
      'priority': priority.index,
      'dueDate': dueDate?.millisecondsSinceEpoch,
      'reminderDateTime': reminderDateTime?.millisecondsSinceEpoch,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      isCompleted: map['isCompleted'] == 1,
      category: TodoCategory.values[map['category']],
      priority: TodoPriority.values[map['priority'] ?? 0],
      dueDate: map['dueDate'] != null ? DateTime.fromMillisecondsSinceEpoch(map['dueDate']) : null,
      reminderDateTime: map['reminderDateTime'] != null ? DateTime.fromMillisecondsSinceEpoch(map['reminderDateTime']) : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt']),
    );
  }
}
