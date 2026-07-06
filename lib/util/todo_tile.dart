import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class ToDoTile extends StatelessWidget {

  final String taskName;
  final bool taskcompleted;
  Function(bool?)? onChanged;
  Function(BuildContext)? deleteFunction;
  
  ToDoTile({super.key, 
      required this.taskName, 
      required this.taskcompleted,
      required this.onChanged,
      required this.deleteFunction
      });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 25.0 , right: 25, top: 25),
      child: Slidable(
        endActionPane: ActionPane(
          motion: StretchMotion(), 
          children: [
            SlidableAction(
              onPressed: deleteFunction,
              icon:  Icons.delete_forever,
              backgroundColor: Colors.red,
              borderRadius: BorderRadius.circular(12),
            )
          ]
          ),
        child: Container(
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.yellow),
          child:Row(
            children: [
              //Check Box
              Checkbox(
                value: taskcompleted, 
                onChanged: onChanged,
                activeColor: Colors.black,),
              //Task Name
              Text(
                taskName,
                style: TextStyle(decoration: taskcompleted
                ?TextDecoration.lineThrough
                : TextDecoration.none,
                ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}