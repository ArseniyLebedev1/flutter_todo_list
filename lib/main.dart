import 'package:flutter/material.dart';

void main() {
  runApp(const TodoApp());
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo List',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const TodoListPage(),
    );
  }
}

class Todo {
  final int id;
  final String title;
  final String text;
  final DateTime createdAt;
  bool isDone;

  Todo({
    required this.id,
    required this.title,
    required this.text,
    required this.createdAt,
    this.isDone = false,
  });
}

class TodoListPage extends StatefulWidget {
  const TodoListPage({super.key});

  @override
  State<TodoListPage> createState() => _TodoListPageState();
}

class _TodoListPageState extends State<TodoListPage> {
  final List<Todo> _todos = [];
  int _nextId = 1;

  void _openCreateTodoSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return TodoCreateSheet(
          onSubmit: (title, text) {
            _addTodo(title, text);
          },
        );
      },
    );
  }

  void _addTodo(String title, String text) {
    final todo = Todo(
      id: _nextId++,
      title: title,
      text: text,
      createdAt: DateTime.now(),
    );
    setState(() {
      _todos.insert(0, todo);
    });
  }

  void _toggleDone(Todo todo) {
    setState(() {
      todo.isDone = !todo.isDone;
    });
  }

  void _deleteTodo(Todo todo) {
    setState(() {
      _todos.remove(todo);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEmpty = _todos.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo List'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreateTodoSheet,
        child: const Icon(Icons.add),
      ),
      body: isEmpty
          ? const _EmptyState()
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: _todos.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final todo = _todos[index];
                final titleStyle = TextStyle(
                  decoration: todo.isDone ? TextDecoration.lineThrough : null,
                  fontWeight: FontWeight.w600,
                );

                return Dismissible(
                  key: ValueKey(todo.id),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => _deleteTodo(todo),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 16),
                    color: Colors.red.shade400,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  child: Card(
                    elevation: 0.5,
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(todo.id.toString()),
                      ),
                      title: Text(todo.title, style: titleStyle),
                      subtitle: Text(
                        todo.text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Checkbox(
                        value: todo.isDone,
                        onChanged: (_) => _toggleDone(todo),
                      ),
                      onTap: () => _toggleDone(todo),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class TodoCreateSheet extends StatefulWidget {
  final void Function(String title, String text) onSubmit;

  const TodoCreateSheet({super.key, required this.onSubmit});

  @override
  State<TodoCreateSheet> createState() => _TodoCreateSheetState();
}

class _TodoCreateSheetState extends State<TodoCreateSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _textController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    widget.onSubmit(
      _titleController.text.trim(),
      _textController.text.trim(),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Create Todo',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
              validator: (value) {
                final v = value?.trim() ?? '';
                if (v.isEmpty) return 'Title is required';
                if (v.length < 2) return 'Title is too short';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _textController,
              decoration: const InputDecoration(
                labelText: 'Text',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
              validator: (value) {
                final v = value?.trim() ?? '';
                if (v.isEmpty) return 'Text is required';
                return null;
              },
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _handleSubmit,
                child: const Text('Create'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('No todos yet. Tap + to create one.'),
    );
  }
}
