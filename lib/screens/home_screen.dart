
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/todo.dart';
import '../providers/todo_provider.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Open the new Todo screen
  void _openNewTodo(BuildContext context) {
    Navigator.pushNamed(context, '/todo/new');
  }

  // Open an existing Todo
  void _openTodo(BuildContext context, String id) {
    Navigator.pushNamed(context, '/todo/$id');
  }

  // Delete a Todo with Undo support
  void _deleteTodo(BuildContext context, Todo todo) {
    final provider = context.read<TodoProvider>();
    final deletedTodo = provider.deleteTodo(todo.id);

    if (deletedTodo == null) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${deletedTodo.title}" deleted'),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () {
              provider.restoreTodo(deletedTodo);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TodoProvider>(
      builder: (context, provider, child) {
        final todos = provider.todos;
        final isDark = provider.isDarkMode;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Daymark',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Switch theme',
                onPressed: provider.toggleTheme,
                icon: Icon(
                  isDark ? Icons.light_mode : Icons.dark_mode,
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),

          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Stay focused.',
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'Make today count, one task at a time.',
                    style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 24),

                  _TaskSummary(
                    remaining: provider.remainingTasks,
                    completed: provider.completedTasks,
                  ),

                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'My Tasks',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${todos.length} total',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Expanded(
                    child: todos.isEmpty
                        ? _EmptyTasks(
                      onAdd: () => _openNewTodo(context),
                    )
                        : ListView.builder(
                      itemCount: todos.length,
                      padding: const EdgeInsets.only(bottom: 80),
                      itemBuilder: (context, index) {
                        final todo = todos[index];

                        return _TodoTile(
                          key: ValueKey(todo.id),
                          todo: todo,
                          onToggle: () {
                            provider.toggleTodo(todo.id);
                          },
                          onTap: () {
                            _openTodo(context, todo.id);
                          },
                          onDelete: () {
                            _deleteTodo(context, todo);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          floatingActionButton: FloatingActionButton(
            onPressed: () => _openNewTodo(context),
            tooltip: 'Add todo',
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}

// Task summary section
class _TaskSummary extends StatelessWidget {
  final int remaining;
  final int completed;

  const _TaskSummary({
    required this.remaining,
    required this.completed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SummaryItem(
              label: 'Remaining',
              value: remaining,
            ),
          ),
          Container(
            width: 1,
            height: 42,
            color: Colors.white30,
          ),
          Expanded(
            child: _SummaryItem(
              label: 'Completed',
              value: completed,
            ),
          ),
        ],
      ),
    );
  }
}

// Individual summary item
class _SummaryItem extends StatelessWidget {
  final String label;
  final int value;

  const _SummaryItem({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Text(
            '$value',
            key: ValueKey(value),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

// Individual Todo item
class _TodoTile extends StatelessWidget {
  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _TodoTile({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final dueDate = todo.dueDate;

    final dateText = dueDate == null
        ? null
        : '${dueDate.day.toString().padLeft(2, '0')}/'
        '${dueDate.month.toString().padLeft(2, '0')}/'
        '${dueDate.year}';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Theme.of(context).cardColor,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 5,
        ),

        // Completion checkbox
        leading: Checkbox(
          value: todo.isCompleted,
          onChanged: (_) => onToggle(),
        ),

        // Todo title
        title: Text(
          todo.title,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            decoration: todo.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            color: todo.isCompleted
                ? Theme.of(context).colorScheme.onSurfaceVariant
                : null,
          ),
        ),

        // Optional due date
        subtitle: dateText == null
            ? null
            : Row(
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 14,
            ),
            const SizedBox(width: 6),
            Text('Due: $dateText'),
          ],
        ),

        // Delete button
        trailing: IconButton(
          tooltip: 'Delete todo',
          onPressed: onDelete,
          icon: const Icon(
            Icons.delete_outline,
            color: Colors.redAccent,
          ),
        ),

        // Open Todo details
        onTap: onTap,
      ),
    );
  }
}

// Empty Todo list
class _EmptyTasks extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyTasks({
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_alt,
            size: 64,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          const Text(
            'No todos yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Your task list is empty.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add your first todo'),
          ),
        ],
      ),
    );
  }
}
