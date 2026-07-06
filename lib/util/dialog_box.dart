import 'package:flutter/material.dart';
import 'package:todoapp/util/my_button.dart';

class DialogBox extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSave;
  final VoidCallback onCancel;
  final bool isEditing; // TRUE = Edit Mode (Show Checkbox), FALSE = Create Mode (Hide Checkbox)
  final bool initialCompleted;
  final ValueChanged<bool>? onCompletionChanged;

  const DialogBox({
    super.key, 
    required this.controller,
    required this.onSave,
    required this.onCancel,
    required this.isEditing, // Required now
    this.initialCompleted = false,
    this.onCompletionChanged,
  });

  @override
  State<DialogBox> createState() => _DialogBoxState();
}

class _DialogBoxState extends State<DialogBox> {
  late bool _isCompleted;

  @override
  void initState() {
    super.initState();
    _isCompleted = widget.initialCompleted;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.yellow.shade200,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        widget.isEditing ? "Edit Task" : "New Task",
        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: widget.controller,
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
                hintText: widget.isEditing ? "Update task..." : "What needs to be done?",
                hintStyle: TextStyle(color: Colors.grey.shade500),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
            ),
            
            // CONDITIONAL RENDERING: Only show in Edit Mode
            if (widget.isEditing) ...[
              const SizedBox(height: 16),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: _isCompleted ? Colors.teal.shade50 : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _isCompleted ? Colors.teal.shade200 : Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    Checkbox(
                      value: _isCompleted,
                      activeColor: Colors.teal.shade400,
                      checkColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      onChanged: (val) {
                        setState(() => _isCompleted = val ?? false);
                        widget.onCompletionChanged?.call(_isCompleted);
                      },
                    ),
                    Expanded(
                      child: Text(
                        _isCompleted ? "Mark as Completed" : "Mark as Incomplete",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          decoration: _isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                          color: _isCompleted ? Colors.teal.shade700 : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.end,
      actionsPadding: const EdgeInsets.only(right: 16, bottom: 8),
      actions: [
        TextButton(
          onPressed: widget.onCancel,
          style: TextButton.styleFrom(foregroundColor: Colors.grey.shade700),
          child: const Text("CANCEL"),
        ),
        ElevatedButton(
          onPressed: widget.onSave,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal.shade400,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: Text(widget.isEditing ? "UPDATE" : "SAVE"),
        ),
      ],
    );
  }
}
