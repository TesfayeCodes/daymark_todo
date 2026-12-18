
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/todo.dart';
import '../providers/todo_provider.dart';

class EditTaskScreen extends StatefulWidget {
  const EditTaskScreen({super.key});

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController =
  TextEditingController();

  final TextEditingController _noteController =
  TextEditingController();

  String? _todoId;
  DateTime? _dueDate;

  bool _initialized = false;

  bool get _isEditing => _todoId != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) return;

    final routeName = ModalRoute.of(context)?.settings.name ?? '/';
    final uri = Uri.parse(routeName);

    // New Todo: /todo/new
    if (uri.path == '/todo/new') {
      _todoId = null;
    }

    // Existing Todo: /todo/:id
    else if (uri.pathSegments.length == 2 &&
        uri.pathSegments[0] == 'todo') {
      _todoId = uri.pathSegments[1];
    }

    // Load existing Todo information
    if (_todoId != null) {
      final todo = context.read<TodoProvider>()
          .getTodoById(_todoId!);

      if (todo != null) {
        _titleController.text = todo.title;
        _noteController.text = todo.note ?? '';
        _dueDate = todo.dueDate;
      }
    }

    _titleController.addListener(_onTitleChanged);

    _initialized = true;
  }

  void _onTitleChanged() {
    setState(() {});
  }

  // Select a due date
  Future<void> _selectDueDate() async {
    final now = DateTime.now();

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 10),
      helpText: 'Select due date',
    );

    if (selectedDate != null) {
      setState(() {
        _dueDate = selectedDate;
      });
    }
  }

  // Remove selected due date
  void _clearDueDate() {
    setState(() {
      _dueDate = null;
    });
  }

  // Save new or updated Todo
  void _saveTask() {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<TodoProvider>();

    final title = _titleController.text.trim();
    final note = _noteController.text.trim();

    if (_isEditing) {
      provider.updateTodo(
        _todoId!,
        title,
        note: note.isEmpty ? null : note,
        dueDate: _dueDate,
        clearNote: note.isEmpty,
        clearDueDate: _dueDate == null,
      );
    } else {
      provider.addTodo(
        title,
        note: note.isEmpty ? null : note,
        dueDate: _dueDate,
      );
    }

    Navigator.pop(context);
  }

  // Delete an existing Todo
  void _deleteTask() {
    if (_todoId == null) return;

    final provider = context.read<TodoProvider>();
    final deletedTodo = provider.deleteTodo(_todoId!);

    if (deletedTodo == null) return;

    Navigator.pop(context);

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

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  @override
  void dispose() {
    _titleController.removeListener(_onTitleChanged);
    _titleController.dispose();
    _noteController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TodoProvider>();

    final Todo? selectedTodo = _isEditing
        ? provider.getTodoById(_todoId!)
        : null;

    // Handle invalid or deleted Todo IDs
    if (_isEditing && selectedTodo == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Todo Details'),
        ),
        body: const Center(
          child: Text(
            'Todo not found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    final title = _titleController.text.trim();

    final canSave = title.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Todo' : 'New Todo',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Delete todo',
              onPressed: _deleteTask,
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.redAccent,
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),

      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),

                Text(
                  _isEditing ? 'Update your task' : 'Create a new task',
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  _isEditing
                      ? 'Make changes to your task and save them.'
                      : 'Add a task and keep your day organized.',
                  style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 32),

                // Title field
                const Text(
                  'Title *',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 10),

                TextFormField(
                  controller: _titleController,
                  autofocus: true,
                  maxLength: 100,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'Enter your task title',
                    prefixIcon: Icon(Icons.edit_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a task title.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // Optional note
                const Text(
                  'Note (Optional)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 10),

                TextFormField(
                  controller: _noteController,
                  maxLines: 4,
                  maxLength: 500,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Add more details about this task...',
                    prefixIcon: Icon(Icons.notes_outlined),
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 20),

                // Optional due date
                const Text(
                  'Due Date (Optional)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 10),

                InkWell(
                  onTap: _selectDueDate,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _dueDate == null
                                ? 'Choose a due date'
                                : _formatDate(_dueDate!),
                            style: TextStyle(
                              color: _dueDate == null
                                  ? Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant
                                  : null,
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),

                if (_dueDate != null) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _clearDueDate,
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Remove date'),
                    ),
                  ),
                ],

                const SizedBox(height: 40),

                // Save button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: canSave ? _saveTask : null,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(
                      _isEditing ? 'Save Changes' : 'Create Todo',
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Cancel button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
