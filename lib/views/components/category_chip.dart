import 'package:flutter/material.dart';
import '../../models/todo_model.dart';

class CategoryChip extends StatelessWidget {
  final String label;
  final TodoCategory? category;
  final bool isSelected;
  final Function(TodoCategory?) onSelected;

  const CategoryChip({
    super.key,
    required this.label,
    required this.category,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (bool selected) {
          onSelected(selected ? category : null);
        },
        selectedColor: Colors.blue.withOpacity(0.3),
        checkmarkColor: Colors.blue,
      ),
    );
  }
}
