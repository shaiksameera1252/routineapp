import 'package:flutter/material.dart';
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

class todoapp extends StatefulWidget {
  _todoappstate createState() => _todoappstate();
}

class _todoappstate extends State<todoapp> {
  List<Task> tasks = [];
  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final StringTasks = prefs.getStringList('tasks') ?? [];
    setState(() {
      tasks = StringTasks.map((str) => Task.fromPrefString(str)).toList();
    });
  }

  // Future<void> _loadTasks() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     // Filter out invalid tasks from SharedPreferences
  //     tasks = (prefs.getStringList('tasks') ?? [])
  //         .where(_isValidTask)
  //         .toList();
  //   });
  // }
  Future<void> _saveTasks() async {
    final pref = await SharedPreferences.getInstance();
    final StringTasks = tasks.map((Task) => Task.toprefstring()).toList();
    await pref.setStringList('tasks', StringTasks);
  }

  void _addTask(String time, String title) {
    setState(() {
      var task = Task(time: time, taskName: title, isCompleted: false);
      tasks.add(task);
    });
    _saveTasks();
  }

  void _toggleTask(int index, bool value) {
    setState(() {
      tasks[index].isCompleted = value;
    });
    _saveTasks();
  }
  //   void _toggleTask(int index, bool value) {
  //   // Ensure the task is valid
  //   if (_isValidTask(tasks[index])) {
  //     final parts = tasks[index].split('|');
  //     final time = parts[0];
  //     final title = parts[1];
  //     final isCompleted = value;

  //     setState(() {
  //       tasks[index] = '$time|$title|$isCompleted';
  //     });
  //     _saveTasks();
  //   }
  // }

  // Delete a task

  void _deleteTask(int index) {
    setState(() {
      tasks.removeAt(index);
    });
    _saveTasks();
  }

  void _showAddTaskDailog() {
    final TextEditingController timeController = TextEditingController();
    final TextEditingController titleController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Add New Tasks'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: timeController,
                decoration: InputDecoration(labelText: "Time(E.g 8:00-9:00Am)"),
              ),
              TextField(
                controller: titleController,
                decoration: InputDecoration(labelText: "Task Name"),
              ),
            ],
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(backgroundColor: Colors.indigo),
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('cancel', style: TextStyle(color: Colors.white)),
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

  bool _isValidTask(String task) {
    final parts = task.split('|');
    return parts.length == 3;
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
          'ToDoList',
          style: TextStyle(
            color: Colors.white,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDailog,
        child: Icon(Icons.add),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              // Only show Pending if there are pending tasks
              if (pendingTasks.isNotEmpty)
                _buildSection("Pending", pendingTasks),

              // Only show Completed if there are completed tasks
              if (completedTasks.isNotEmpty)
                _buildSection("Completed", completedTasks, isCompleted: true),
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
        if (taskList.isNotEmpty)
          Text(
            title,

            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isCompleted ? Colors.green : Colors.indigo,
            ),
          ),
        SizedBox(height: 10),
        if (taskList.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10.0),
            child: Text(
              'No tasks available.',
              style: TextStyle(
                color: Colors.white,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),

        //  if (taskList.isEmpty) SizedBox(height: 10),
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
                onTap: () {
                  int originalIndex = tasks.indexOf(taskList[index]);
                  _toggleTask(originalIndex, !taskList[index].isCompleted);
                },
                trailing: IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    int originalIndex = tasks.indexOf(taskList[index]);
                    _deleteTask(originalIndex);
                  },
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
