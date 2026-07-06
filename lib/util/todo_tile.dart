import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/todo_model.dart';

class ToDoTile extends StatelessWidget {
  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ToDoTile({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    // Indicator Dots (Tag + Date Status)
    final List<Color> dots = [];
    if (todo.categoryIndex > 0) dots.add(Colors.teal);
    if (todo.dueDate != null) {
      if (todo.isOverdue) {
        dots.add(Colors.red);
      } else if (todo.isDueSoon) dots.add(Colors.orange);
      else dots.add(Colors.grey);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Slidable(
        key: ValueKey(todo.id),
        // EDIT (Swipe Left -> Right)
        startActionPane: ActionPane(
          motion: const StretchMotion(),
          extentRatio: 0.22,
          children: [
            SlidableAction(
              onPressed: (_) => onEdit(),
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              icon: Icons.edit_rounded,
              label: 'Edit',
              borderRadius: BorderRadius.circular(12),
              autoClose: true,
            ),
          ],
        ),
        // DELETE (Swipe Right -> Left)
        endActionPane: ActionPane(
          motion: const StretchMotion(),
          extentRatio: 0.22,
          children: [
            SlidableAction(
              onPressed: (_) => onDelete(),
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              icon: Icons.delete_forever_rounded,
              label: 'Delete',
              borderRadius: BorderRadius.circular(12),
              autoClose: true,
            ),
          ],
        ),
        child: Material(
          color: Colors.yellow[300],
          borderRadius: BorderRadius.circular(10),
          elevation: 0,
          child: InkWell(
            // TAP = HIGHLIGHT ONLY (Ripple). NO TOGGLE.
            onTap: () {}, 
            borderRadius: BorderRadius.circular(10),
            splashColor: Colors.teal.withOpacity(0.12),
            highlightColor: Colors.teal.withOpacity(0.05),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
                children: [
                  // CHECKBOX = ONLY WAY TO TOGGLE
                  Transform.scale(
                    scale: 1.15,
                    child: Checkbox(
                      value: todo.isCompleted,
                      onChanged: (_) => onToggle(),
                      activeColor: const Color.fromARGB(255, 0, 0, 0),
                      checkColor: Colors.white,
                      side: BorderSide(color: Colors.black54, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // TITLE
                  Expanded(
                    child: Text(
                      todo.title,
                      style: GoogleFonts.pixelifySans(
                        fontSize: 17,
                        color: Colors.black87,
                        height: 1.2,
                        decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
                        decorationColor: Colors.black45,
                        decorationThickness: 2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // METADATA DOTS
                  if (dots.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: dots.map((c) => Container(
                        margin: const EdgeInsets.only(left: 6),
                        width: 6, height: 6,
                        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                      )).toList(),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
