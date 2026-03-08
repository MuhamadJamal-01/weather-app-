import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/todo_model.dart';
import '../../../view_models/todo_view_model.dart';

class TodoFilterSheet extends StatelessWidget {
  const TodoFilterSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<TodoViewModel>(context);

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Filter & Sort', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const Divider(),
          const Text('Category', style: TextStyle(fontWeight: FontWeight.bold)),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: viewModel.filterCategory == null,
                onSelected: (_) => viewModel.setFilterCategory(null),
              ),
              ...TodoCategory.values.map((cat) => ChoiceChip(
                    label: Text(cat.name),
                    selected: viewModel.filterCategory == cat,
                    onSelected: (_) => viewModel.setFilterCategory(cat),
                  )),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Status', style: TextStyle(fontWeight: FontWeight.bold)),
          Row(
            children: [
              ChoiceChip(
                label: const Text('Active'),
                selected: viewModel.filterCompleted == false,
                onSelected: (_) => viewModel.setFilterCompleted(false),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Completed'),
                selected: viewModel.filterCompleted == true,
                onSelected: (_) => viewModel.setFilterCompleted(true),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Both'),
                selected: viewModel.filterCompleted == null,
                onSelected: (_) => viewModel.setFilterCompleted(null),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Sort By', style: TextStyle(fontWeight: FontWeight.bold)),
          Row(
            children: [
              ChoiceChip(
                label: const Text('Date'),
                selected: viewModel.sortOption == TodoSortOption.Date,
                onSelected: (_) => viewModel.setSortOption(TodoSortOption.Date),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Priority'),
                selected: viewModel.sortOption == TodoSortOption.Priority,
                onSelected: (_) => viewModel.setSortOption(TodoSortOption.Priority),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Apply'),
            ),
          ),
        ],
      ),
    );
  }
}
