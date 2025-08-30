// import 'dart:ffi';

// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class task{
//   String time;
//   String taskName;
//   bool isCompleted;
//   task({required this.time,required this.taskName,required this.isCompleted});
   
// }
//  class app extends StatefulWidget{
//   _appstate createState() => _appstate();
//  }
//  class _appstate extends State<app>{
//   @override
//     Void initState() {
//       super.initState();
//       _loadTasks;
//     }
//    import 'package:routineapp/old.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// Future<void>_loadTasks()async{
//     final pref = await SharedPreferences.getInstance();
//     final stringTasks = pref.getStringList('taks')??[];
//     setstate((){
//       tasks = stringTasks.map((str)=> Task.fromPrefString(str)).toList();
//     })
//    } 
// Future<void>_saveTasks()async{
//   final pref = await SharedPreferences.getInstance();
//   final stringTasks = tasks.map((task)=> task.toprefstring()).toList();
//   await pref.setStringList('tasks'stringTasks);
// }
   
// void _addTask(String time , String title){
//   setstate((){
//     tasks.add(Task(time: time, taskName:title, isCompleted : false));
//   })
//   _saveTasks();
// }






//   Future<void> _saveTasks() async {
//     final pref = await SharedPreferences.getInstance();
//     final stringTasks = tasks.map((task) => task.toprefstring()).toList();
//     await pref.setStringList('tasks', stringTasks);
//   }