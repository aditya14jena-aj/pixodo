import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:todoapp/data/database.dart';
import 'package:todoapp/util/dialog_box.dart';
import 'package:todoapp/util/todo_tile.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _mybox = Hive.box("mybox");
  ToDoDataBase db = ToDoDataBase();
  final _controller = TextEditingController();
  
  int? _editingIndex; 
  bool _dialogCompletionStatus = false; // Tracks checkbox state ONLY in Edit mode

  @override
  void initState() {
    if (_mybox.get("TODOLIST") == null) {
      db.createInitialData();
    } else {
      db.loadData();
    }
    super.initState();
  }

  void checkBoxChanged(bool? value, int index) {
    setState(() {
      db.toDoList[index][1] = !db.toDoList[index][1];
    });
    db.updateDataBase();
  }

  // --- 1. CREATE NEW TASK (FAB) ---
  // Simple dialog, NO completion option. Defaults to false.
  void createNewTask() {
    _controller.clear();
    _editingIndex = null;
    
    showDialog(
      context: context, 
      builder: (context) => DialogBox(
        controller: _controller,
        onSave: _saveNewTask,
        onCancel: () => Navigator.pop(context),
        isEditing: false, // Flag: FALSE -> Hides completion checkbox
      ),
    );
  }

  void _saveNewTask() {
    if (_controller.text.trim().isEmpty) return; // Validation
    
    setState(() {
      db.toDoList.add([_controller.text.trim(), false]); // Always false for new
      _controller.clear();
    });
    Navigator.pop(context);
    db.updateDataBase();
  }

  // --- 2. EDIT EXISTING TASK (SLIDABLE) ---
  // Dialog WITH completion option.
  void editTask(int index) {
    _editingIndex = index;
    _controller.text = db.toDoList[index][0];
    _dialogCompletionStatus = db.toDoList[index][1]; // Sync current status

    showDialog(
      context: context, 
      builder: (context) => DialogBox(
        controller: _controller,
        onSave: _saveEditedTask,
        onCancel: () {
          _editingIndex = null;
          Navigator.pop(context);
        },
        isEditing: true, // Flag: TRUE -> Shows completion checkbox
        initialCompleted: _dialogCompletionStatus,
        onCompletionChanged: (val) => _dialogCompletionStatus = val,
      ),
    );
  }

  void _saveEditedTask() {
    if (_controller.text.trim().isEmpty) return;

    setState(() {
      db.toDoList[_editingIndex!][0] = _controller.text.trim();
      db.toDoList[_editingIndex!][1] = _dialogCompletionStatus; // Save toggled status
      _controller.clear();
      _editingIndex = null;
    });
    Navigator.pop(context);
    db.updateDataBase();
  }

  void deleteTask(int index) {
    setState(() {
      db.toDoList.removeAt(index);
    });
    db.updateDataBase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.yellow.shade100,
      appBar: AppBar(
        title: const Text(
          'TO DO',
          style: TextStyle(fontSize: 32.0, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.yellow.shade100,
        foregroundColor: Colors.black87,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: createNewTask,
        backgroundColor: Colors.teal.shade400, // Match Edit button aesthetic
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_rounded),
      ),
      body: ListView.builder(
        itemCount: db.toDoList.length,
        itemBuilder: (context, index) {
          return ToDoTile(
            taskName: db.toDoList[index][0],
            taskcompleted: db.toDoList[index][1],
            onChanged: (value) => checkBoxChanged(value, index),
            deleteFunction: (ctx) => deleteTask(index),
            editFunction: (ctx) => editTask(index), // Pass index specific callback
          );
        },
      ),
    );
  }
}
