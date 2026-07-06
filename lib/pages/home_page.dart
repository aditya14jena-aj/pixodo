import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../providers/todo_provider.dart';
import '../data/todo_model.dart';
import '../util/todo_tile.dart';
import '../util/dialog_box.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<TodoProvider>().init());
  }

  void _openDialog({Todo? todo}) {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (_) => DialogBox(
        todo: todo,
        onSave: (title, {int? dueDate, int category = 0, bool isCompleted = false}) {
          final p = context.read<TodoProvider>();
          if (todo == null) {
            return p.add(title, dueDate: dueDate, category: category, isCompleted: isCompleted);
          } else {
            todo.title = title; 
            todo.dueDate = dueDate; 
            todo.categoryIndex = category;
            todo.isCompleted = isCompleted;
            return p.update(todo);
          }
        },
        onCancel: () => Navigator.pop(context),
      ),
    );
  }

  void _confirmDelete(Todo todo) {
    HapticFeedback.mediumImpact();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: Colors.yellow[300],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Delete?', style: GoogleFonts.pixelifySans(fontWeight: FontWeight.bold)),
      content: Text('"${todo.title}"', style: GoogleFonts.pixelifySans()),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('CANCEL', style: GoogleFonts.pixelifySans(color: Colors.grey[700]))),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))), onPressed: () { context.read<TodoProvider>().delete(todo); Navigator.pop(ctx); }, child: Text('DELETE', style: GoogleFonts.pixelifySans())),
      ],
    ));
  }

  // FILTER: Long Press AppBar Title
  void _showFilterSheet() {
    HapticFeedback.selectionClick();
    final provider = context.read<TodoProvider>();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.yellow[200],
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, margin: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(2))),
          Text('Filter', style: GoogleFonts.pixelifySans(fontSize: 20, fontWeight: FontWeight.bold)),
          ...['All', 'Active', 'Completed'].map((f) => ListTile(
            title: Text(f, style: GoogleFonts.pixelifySans(fontSize: 18, color: provider.filter == f ? Colors.teal : Colors.black87)),
            trailing: provider.filter == f ? const Icon(Icons.check, color: Colors.teal, size: 20) : null,
            onTap: () { provider.setFilter(f); Navigator.pop(context); },
          )),
        ],
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.yellow[200],
      appBar: AppBar(
        title: GestureDetector(
          onLongPress: _showFilterSheet, // HIDDEN FEATURE: Filter
          child: Text('TO DO', style: GoogleFonts.pixelifySans(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black87)),
        ),
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.yellow[200],
        foregroundColor: Colors.black87,
      ),
      body: Consumer<TodoProvider>(
        builder: (ctx, provider, _) {
          final todos = provider.todos;
          
          return Stack(
            children: [
              // REORDERABLE LIST: Long Press to Drag (Mobile) / Handle (Web)
              ReorderableListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 100),
                itemCount: todos.length,
                onReorder: provider.reorder,
                // Visual feedback while dragging
                proxyDecorator: (child, index, animation) => Material(
                  elevation: 8, 
                  color: Colors.yellow[300], 
                  borderRadius: BorderRadius.circular(10), 
                  child: child
                ),
                itemBuilder: (ctx, index) {
                  final todo = todos[index];
                  return ToDoTile(
                    key: ValueKey(todo.id), // CRITICAL for ReorderableListView
                    todo: todo,
                    onToggle: () => provider.toggleComplete(todo),
                    onEdit: () => _openDialog(todo: todo),
                    onDelete: () => _confirmDelete(todo),
                  );
                },
              ),
              // EMPTY STATE
              if (todos.isEmpty)
                Center(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('📝', style: TextStyle(fontSize: 80)),
                    const SizedBox(height: 16),
                    Text('No tasks yet.\nTap + to start.', textAlign: TextAlign.center, style: GoogleFonts.pixelifySans(fontSize: 20, color: Colors.grey[700], height: 1.5)),
                  ]),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openDialog(),
        backgroundColor: const Color.fromARGB(255, 255, 247, 14),
        foregroundColor: const Color.fromARGB(255, 0, 0, 0),
        elevation: 4,
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}
