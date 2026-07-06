import 'package:hive/hive.dart';

class ToDoDataBase{
  List toDoList = [];

  //reference box
  final _mybox = Hive.box('mybox');

  //run this method if this is the first time openeing the app
  void createInitialData(){
    toDoList = [
      ["This is an Todo APP",false],
      ["Made by AJ",false],
    ];
  }
  //load data from db
  void loadData(){
    toDoList = _mybox.get("TODOLIST");
  }
  //update data into db
  void updateDataBase(){
    _mybox.put("TODOLIST", toDoList);
  }


}