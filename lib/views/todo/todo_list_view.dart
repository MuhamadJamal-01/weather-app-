import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../view_models/todo_view_model.dart';
import '../../view_models/theme_view_model.dart';
import '../../models/todo_model.dart';
import '../components/todo_item_tile.dart';
import '../components/category_chip.dart';
import 'widgets/todo_filter_sheet.dart';

class TodoListView extends StatelessWidget {
  const TodoListView({super.key});

  @override
  Widget build(BuildContext context) {
    final todoViewModel = Provider.of<TodoViewModel>(context);
    final themeViewModel = Provider.of<ThemeViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo Pro'),
        elevation: 2,
        actions: [
          IconButton(
            icon: Icon(
              themeViewModel.themeMode == ThemeMode.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: () {
              if (themeViewModel.themeMode == ThemeMode.dark) {
                themeViewModel.setThemeMode(ThemeMode.light);
              } else if (themeViewModel.themeMode == ThemeMode.light) {
                themeViewModel.setThemeMode(ThemeMode.dark);
              } else {
                // From system, go to light
                themeViewModel.setThemeMode(ThemeMode.light);
              }
            },
            tooltip: 'Toggle Theme',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterSheet(context),
          ),
          IconButton(
            icon: todoViewModel.isSyncing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync),
            onPressed: todoViewModel.isSyncing
                ? null
                : () => todoViewModel.syncWithCloud(),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search tasks...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: todoViewModel.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => todoViewModel.setSearchQuery(''),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey[900]
                    : Colors.grey[100],
              ),
              onChanged: (value) => todoViewModel.setSearchQuery(value),
            ),
          ),
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [
                CategoryChip(
                  label: 'All',
                  category: null,
                  isSelected: todoViewModel.filterCategory == null,
                  onSelected: (cat) => todoViewModel.setFilterCategory(null),
                ),
                ...TodoCategory.values.map(
                  (cat) => CategoryChip(
                    label: cat.name,
                    category: cat,
                    isSelected: todoViewModel.filterCategory == cat,
                    onSelected: (cat) => todoViewModel.setFilterCategory(cat),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: todoViewModel.isLoading
                ? const Center(child: CircularProgressIndicator())
                : todoViewModel.todos.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          todoViewModel.searchQuery.isEmpty
                              ? 'No tasks in this category.'
                              : 'No tasks match "${todoViewModel.searchQuery}"',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: todoViewModel.todos.length,
                    itemBuilder: (context, index) {
                      final todo = todoViewModel.todos[index];
                      return TodoItemTile(
                        todo: todo,
                        onToggle: () => todoViewModel.toggleTodoStatus(todo.id),
                        onDelete: () => todoViewModel.deleteTodo(todo.id),
                        onEdit: () => _showEditTodoDialog(context, todo),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTodoDialog(context),
        label: const Text('New Task'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const TodoFilterSheet(),
    );
  }

  void _showAddTodoDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    TodoCategory selectedCategory = TodoCategory.General;
    TodoPriority selectedPriority = TodoPriority.Low;
    DateTime? selectedDueDate;
    DateTime? selectedReminderTime;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final theme = Theme.of(context);

          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              'Create New Task',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: titleController,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: 'Title',
                      hintText: 'What needs to be done?',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: descController,
                    decoration: InputDecoration(
                      labelText: 'Description (Optional)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Category & Priority',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<TodoCategory>(
                          value: selectedCategory,
                          decoration: InputDecoration(
                            labelText: 'Category',
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          items: TodoCategory.values.map((cat) {
                            return DropdownMenuItem(
                              value: cat,
                              child: Text(cat.name),
                            );
                          }).toList(),
                          onChanged: (val) =>
                              setState(() => selectedCategory = val!),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<TodoPriority>(
                          value: selectedPriority,
                          decoration: InputDecoration(
                            labelText: 'Priority',
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          items: TodoPriority.values.map((prio) {
                            return DropdownMenuItem(
                              value: prio,
                              child: Text(prio.name),
                            );
                          }).toList(),
                          onChanged: (val) =>
                              setState(() => selectedPriority = val!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Deadline & Reminder',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today),
                    title: Text(
                      selectedDueDate == null
                          ? 'Set Due Date'
                          : DateFormat(
                              'MMM d, yyyy - HH:mm',
                            ).format(selectedDueDate!),
                    ),
                    trailing: const Icon(Icons.edit, size: 20),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );
                        if (time != null) {
                          setState(() {
                            selectedDueDate = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              time.hour,
                              time.minute,
                            );
                          });
                        }
                      }
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.notifications_active_outlined),
                    title: Text(
                      selectedReminderTime == null
                          ? 'Set Reminder'
                          : DateFormat(
                              'MMM d, HH:mm',
                            ).format(selectedReminderTime!),
                    ),
                    subtitle:
                        selectedReminderTime != null && selectedDueDate != null
                        ? Text(
                            '${selectedDueDate!.difference(selectedReminderTime!).inMinutes} mins before deadline',
                            style: const TextStyle(fontSize: 10),
                          )
                        : null,
                    trailing: const Icon(Icons.edit, size: 20),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: selectedDueDate ?? DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );
                        if (time != null) {
                          setState(() {
                            selectedReminderTime = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              time.hour,
                              time.minute,
                            );
                          });
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (titleController.text.isNotEmpty) {
                    Provider.of<TodoViewModel>(context, listen: false).addTodo(
                      Todo(
                        title: titleController.text,
                        description: descController.text,
                        category: selectedCategory,
                        priority: selectedPriority,
                        dueDate: selectedDueDate,
                        reminderDateTime: selectedReminderTime,
                      ),
                    );
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                child: const Text('Save Task'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEditTodoDialog(BuildContext context, Todo todo) {
    final titleController = TextEditingController(text: todo.title);
    final descController = TextEditingController(text: todo.description);
    TodoCategory selectedCategory = todo.category;
    TodoPriority selectedPriority = todo.priority;
    DateTime? selectedDueDate = todo.dueDate;
    DateTime? selectedReminderTime = todo.reminderDateTime;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final theme = Theme.of(context);

          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              'Edit Task',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: titleController,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: 'Title',
                      hintText: 'What needs to be done?',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: descController,
                    decoration: InputDecoration(
                      labelText: 'Description (Optional)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Category & Priority',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<TodoCategory>(
                          value: selectedCategory,
                          decoration: InputDecoration(
                            labelText: 'Category',
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          items: TodoCategory.values.map((cat) {
                            return DropdownMenuItem(
                              value: cat,
                              child: Text(cat.name),
                            );
                          }).toList(),
                          onChanged: (val) =>
                              setState(() => selectedCategory = val!),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<TodoPriority>(
                          value: selectedPriority,
                          decoration: InputDecoration(
                            labelText: 'Priority',
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          items: TodoPriority.values.map((prio) {
                            return DropdownMenuItem(
                              value: prio,
                              child: Text(prio.name),
                            );
                          }).toList(),
                          onChanged: (val) =>
                              setState(() => selectedPriority = val!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Deadline & Reminder',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today),
                    title: Text(
                      selectedDueDate == null
                          ? 'Set Due Date'
                          : DateFormat(
                              'MMM d, yyyy - HH:mm',
                            ).format(selectedDueDate!),
                    ),
                    trailing: const Icon(Icons.edit, size: 20),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: selectedDueDate ?? DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.fromDateTime(
                            selectedDueDate ?? DateTime.now(),
                          ),
                        );
                        if (time != null) {
                          setState(() {
                            selectedDueDate = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              time.hour,
                              time.minute,
                            );
                          });
                        }
                      }
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.notifications_active_outlined),
                    title: Text(
                      selectedReminderTime == null
                          ? 'Set Reminder'
                          : DateFormat(
                              'MMM d, HH:mm',
                            ).format(selectedReminderTime!),
                    ),
                    subtitle:
                        selectedReminderTime != null && selectedDueDate != null
                        ? Text(
                            '${selectedDueDate!.difference(selectedReminderTime!).inMinutes} mins before deadline',
                            style: const TextStyle(fontSize: 10),
                          )
                        : null,
                    trailing: const Icon(Icons.edit, size: 20),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate:
                            selectedReminderTime ??
                            selectedDueDate ??
                            DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.fromDateTime(
                            selectedReminderTime ?? DateTime.now(),
                          ),
                        );
                        if (time != null) {
                          setState(() {
                            selectedReminderTime = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              time.hour,
                              time.minute,
                            );
                          });
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (titleController.text.isNotEmpty) {
                    final updated = Todo(
                      id: todo.id,
                      title: titleController.text,
                      description: descController.text,
                      isCompleted: todo.isCompleted,
                      category: selectedCategory,
                      priority: selectedPriority,
                      dueDate: selectedDueDate,
                      reminderDateTime: selectedReminderTime,
                      createdAt: todo.createdAt,
                    );
                    Provider.of<TodoViewModel>(
                      context,
                      listen: false,
                    ).updateTodo(updated);
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                child: const Text('Save Changes'),
              ),
            ],
          );
        },
      ),
    );
  }
}
