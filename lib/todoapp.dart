import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Task {
  String time;
  String taskName;
  bool isCompleted;

  Task({required this.time, required this.taskName, required this.isCompleted});

  String toprefstring() {
    return "$time|$taskName|$isCompleted";
  }

  factory Task.fromPrefString(String str) {
    final parts = str.split('|');
    return Task(
      time: parts[0],
      taskName: parts[1],
      isCompleted: parts[2].toLowerCase() == 'true',
    );
  }
}

class Todo extends StatefulWidget {
  @override
  _TodoState createState() => _TodoState();
}

class _TodoState extends State<Todo> {
  List<Task> tasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final stringTasks = prefs.getStringList('tasks') ?? [];
    setState(() {
      tasks = stringTasks.map((str) => Task.fromPrefString(str)).toList();
    });
  }

  Future<void> _saveTasks() async {
    final pref = await SharedPreferences.getInstance();
    final stringTasks = tasks.map((task) => task.toprefstring()).toList();
    await pref.setStringList('tasks', stringTasks);
  }
  Future<TimeOfDay?>
  _picktimewithlabel(BuildContext context,String title) async{
    return await showTimePicker(context: context, initialTime: TimeOfDay.now(),
    initialEntryMode: TimePickerEntryMode.input,
    helpText: title
    );
  }

  void _addTask(String time, String title) {
    setState(() {
      tasks.add(Task(time: time, taskName: title, isCompleted: false));
    });
    _saveTasks();
  }

  void _editTask(int index, String time, String title) {
    setState(() {
      tasks[index].time = time;
      tasks[index].taskName = title;
    });
    _saveTasks();
  }

  void _toggleTask(int index, bool value) {
    setState(() {
      tasks[index].isCompleted = value;
    });
    _saveTasks();
  }

  void _deleteTask(int index) {
    setState(() {
      tasks.removeAt(index);
    });
    _saveTasks();
  }
  

  void _showAddTaskDialog() {
    final timeController = TextEditingController();
    final titleController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Add New Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: timeController,
                readOnly: true,
                decoration: InputDecoration(labelText: 'Select Time'),
                onTap: () async{
                  final startTime = await
                  _picktimewithlabel(context, "Select Starting Time");
                  // showTimePicker(context: context, initialTime: TimeOfDay.now(),
                  // initialEntryMode: TimePickerEntryMode.input
                  // );
                  if( startTime != null ){
                    final endtime = await
                    _picktimewithlabel(context, "Select Ending Time");
                    // showTimePicker(context: context, initialTime: startTime,
                    // initialEntryMode: TimePickerEntryMode.input
                    // );
                    if(endtime != null){
                    final now = DateTime.now();
                    final startdatetime = DateTime(
                      now.year,
                      now.month,now.day,startTime.hour,startTime.minute,
                    );
                    final enddatetime = DateTime(
                      now.year,
                      now.month,now.day,endtime.hour,endtime.minute,
                    );
                    final formattedstart = DateFormat('hh:mm a').format(startdatetime);
                    final formattedend = DateFormat('hh:mm a').format(enddatetime);

                    timeController.text =" $formattedstart-$formattedend";
                    }
                  }
                },
           
                // keyboardType: TextInputType.text,
                // inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9:\-\sAPMapm]'))],
                // decoration: InputDecoration(
                //   labelText: "Time (e.g 8:00-9:00AM)",
                // ),  
              ),
              TextField(
                controller: titleController,
                keyboardType: TextInputType.text,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'.*'))],
                decoration: InputDecoration(labelText: "Task Name"),
              ),
            ],
          ),
          
          actions: [
            TextButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel', style: TextStyle(color: Colors.white)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () {
                if (timeController.text.isNotEmpty &&
                    titleController.text.isNotEmpty) {
                  _addTask(timeController.text, titleController.text);
                  Navigator.of(context).pop();
                }
              },
              child: Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showEditTaskDialog(int index) {
    final timeController = TextEditingController(text: tasks[index].time);
    final titleController = TextEditingController(text: tasks[index].taskName);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Edit Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: timeController,
                readOnly: true,
                decoration: InputDecoration(labelText: 'Select Time'),
                onTap: () async{
                  final startTime = await
                  _picktimewithlabel(context, "Select Starting Time");
                  // showTimePicker(context: context, initialTime: TimeOfDay.now(),
                  // initialEntryMode: TimePickerEntryMode.input
                  // );
                  if( startTime != null ){
                    final endtime = await
                    _picktimewithlabel(context, "Select Ending Time");
                    // showTimePicker(context: context, initialTime: startTime,
                    // initialEntryMode: TimePickerEntryMode.input
                    // );
                    if(endtime != null){
                    final now = DateTime.now();
                    final startdatetime = DateTime(
                      now.year,
                      now.month,now.day,startTime.hour,startTime.minute,
                    );
                    final enddatetime = DateTime(
                      now.year,
                      now.month,now.day,endtime.hour,endtime.minute,
                    );
                    final formattedstart = DateFormat('hh:mm a').format(startdatetime);
                    final formattedend = DateFormat('hh:mm a').format(enddatetime);

                    timeController.text =" $formattedstart-$formattedend";
                    }
                  }
                },
           
                // keyboardType: TextInputType.text,
                // inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9:\-\sAPMapm]'))],
                // decoration: InputDecoration(
                //   labelText: "Time (e.g 8:00-9:00AM)",
                // ),  
              ),
              // TextField(
              //   controller: timeController,
              //   keyboardType: TextInputType.datetime,
              //   inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9:\-\sAPMapm]'))],
              //   decoration: InputDecoration(labelText: "Time (e.g 8:00-9:00AM)"),
              // ),
              TextField(
                controller: titleController,
                keyboardType: TextInputType.text,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'.*'))],
                decoration: InputDecoration(labelText: "Task Name"),
              ),
            ],
          ),
          actions: [
            TextButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
              onPressed: () => Navigator.of(context).pop(),
              child: Text("Cancel", style: TextStyle(color: Colors.white)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () {
                if (timeController.text.isNotEmpty &&
                    titleController.text.isNotEmpty) {
                  _editTask(index, timeController.text, titleController.text);
                  Navigator.of(context).pop();
                }
              },
              child: Text("Save", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingTasks = tasks.where((x) => !x.isCompleted).toList();
    final completedTasks = tasks.where((x) => x.isCompleted).toList();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        title: Text(
          'ToDo List',
          style: TextStyle(
            color: Colors.white,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        onPressed: _showAddTaskDialog,
        child: Icon(Icons.add, color: Colors.white),
      ),
      body: tasks.isEmpty
          ? Center(
              child: Text(
                "No Tasks Available",
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    if (pendingTasks.isNotEmpty)
                      _buildSection("Pending", pendingTasks),
                    if (completedTasks.isNotEmpty)
                      _buildSection(
                        "Completed",
                        completedTasks,
                        isCompleted: true,
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSection(
    String title,
    List<Task> taskList, {
    bool isCompleted = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: isCompleted ? Colors.green : Colors.indigo,
          ),
        ),
        SizedBox(height: 10),
        ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: taskList.length,
          itemBuilder: (context, index) {
            return Card(
              color: Colors.grey[900],

              child: ListTile(
                leading: Checkbox(
                  value: taskList[index].isCompleted,
                  onChanged: (bool? value) {
                    int originalIndex = tasks.indexOf(taskList[index]);
                    _toggleTask(originalIndex, value ?? false);
                  },
                ),
                title: Text(
                  taskList[index].taskName,
                  style: TextStyle(
                    color: Colors.white,
                    decoration: taskList[index].isCompleted
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    decorationColor: Colors.white,
                  ),
                ),
                subtitle: Text(
                  taskList[index].time,
                  style: TextStyle(color: Colors.white),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit, color: Colors.blue),
                      onPressed: () {
                        int originalIndex = tasks.indexOf(taskList[index]);
                        _showEditTaskDialog(originalIndex);
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        int originalIndex = tasks.indexOf(taskList[index]);
                        _deleteTask(originalIndex);
                      },
                    ),
                  ],
                ),
                onTap: () {
                  int originalIndex = tasks.indexOf(taskList[index]);
                  _toggleTask(originalIndex, !taskList[index].isCompleted);
                },
              ),
            );
          },
        ),
      ],
    );
  }
}
