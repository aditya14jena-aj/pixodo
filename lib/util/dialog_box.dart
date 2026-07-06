import 'package:flutter/material.dart';
import 'package:todoapp/util/my_button.dart';

class DialogBox extends StatelessWidget {

  final controller;
  VoidCallback onSave;
  VoidCallback onCancel;

  DialogBox({super.key, 
  required this.controller,
  required this.onSave,
  required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.yellow[300],
      content: SingleChildScrollView(
        //height: 120,
        child: Column(

          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          //crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          TextField(
            controller: controller,
            decoration: InputDecoration(border: OutlineInputBorder(),hintText: "ADD A NEW TASK!!"),
          ),    //get user input

          //buttons => save + cancel
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              //save button
              MyButton(text: "SAVE", onPressed: onSave),

              const SizedBox(width: 8),
              
              //Cancel Button
              MyButton(text: "CANCEL", onPressed: onCancel),
            ],
          )
        ],)
      ),
    );
  }
}