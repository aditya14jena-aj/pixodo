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

  //reference hive box
  // final _mybox = Hive.openBox('mybox');
  final _mybox = Hive.box("mybox");
  ToDoDataBase db = ToDoDataBase();

  @override
  void initState() {

    //If this is the first time ever oopeing of app,then create Data!!
    if (_mybox.get("TODOLIST") == null){
      db.createInitialData();
    }
    else{
      //there already data exists
      db.loadData();
    }

    super.initState();
  }

  //text controller
  final _controller = TextEditingController();
  
  // List db.toDoList = [
  //   ["EAT",true],
  //   ["CODE",false],
  //   ["REPEAT",true],
  // ];

  //Checkbox are changes??
  void CheckBoxChanged(bool? value,int index){
    setState(() {
      db.toDoList[index][1] = !db.toDoList[index][1];
    });
    db.updateDataBase();
  }

  //save new task
  void saveNewTask(){
    setState(() {
      db.toDoList.add([_controller.text , false]);
      _controller.clear();
    });
    Navigator.of(context).pop();
    db.updateDataBase();
  }

//create a function to create a new task
void createNewTask(){
  showDialog(context: context, builder: (context){
    return DialogBox(
      controller: _controller,
      onSave: saveNewTask,
      onCancel: ()=> Navigator.of(context).pop(),
    );
  },
  );
}

//delete Task
void deleteTask(int index){
  setState(() {
    db.toDoList.removeAt(index);
  });
  db.updateDataBase();
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.yellow[200],
      appBar: AppBar(
        title: Text('TO DO',
        style: TextStyle(
          fontSize: 32.0,          // Change font size
          fontWeight: FontWeight.bold,
        ),),
        elevation: 0,
        centerTitle: true,
      ),
      
      floatingActionButton: FloatingActionButton(
        onPressed: createNewTask,
         child: Icon((Icons.add)),
        ),

      body: ListView.builder(
        itemCount: db.toDoList.length,
        itemBuilder: (context, index) {
          return ToDoTile(
            taskName: db.toDoList[index][0], 
            taskcompleted: db.toDoList[index][1], 
            onChanged: (value) => CheckBoxChanged(value,index),
            deleteFunction : (context) => deleteTask(index),
          );
        },
      ),
    );
  }
}