import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../model/task.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({Key? key}) : super(key: key);

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  double? _deviceHeight, _deviceWidth;
  String? content;
  Box? _box;

  @override
  Widget build(BuildContext context) {
    _deviceHeight = MediaQuery.of(context).size.height;
    _deviceWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: _deviceHeight! * 0.1,
        title: const Text('Daily Planner'),
      ),
      body: _taskWidget(),
      floatingActionButton: FloatingActionButton(
        onPressed: displayTaskPop,
        child: Icon(Icons.add),
      ),
    );
  }
  Widget _todoList(){
    List tasks = _box!.values.toList();
    return ListView.builder(
        itemCount: tasks.length,
        itemBuilder: (BuildContext context, int index) {
          var task = Task.fromMap(tasks[index]);
          return ListTile(
            title: Text(task.todo),
            subtitle: Text(task.timeStamp.toString()),
            trailing: task.done ? Icon(Icons.check_box_outlined, color: Colors.green,):Icon(Icons.check_box_outline_blank),
            onTap: (){
              task.done = !task.done;
              _box!.putAt(index, task.toMap());
              setState(() {

              });
            },
            onLongPress: (){
              _box!.deleteAt(index);
              setState(() {

              });
            },
          );
        });
  }
  Widget _taskWidget() {
    return FutureBuilder(
      future: Hive.openBox("tasks"),
      builder: (BuildContext context, AsyncSnapshot snapshot) {
        if (snapshot.hasData) {
          _box = snapshot.data;
          return _todoList();
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }

  Widget _tasksList() {
    List tasks = _box!.values.toList();
    return ListView.builder(
      itemCount: tasks.length,
      itemBuilder: (BuildContext context, int index) {
        var task = Task.fromMap(tasks[index]);
        return ListTile(
          title: Text(task.todo),
          subtitle: Text(task.timeStamp.toString()),
          trailing: Icon(
            task.done
                ? Icons.check_box_outlined
                : Icons.check_box_outline_blank,
          ),
        );
      },
    );
  }

  void displayTaskPop() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Add a ToDo"),
          content: TextField(
            onSubmitted: (value) {

              if(content != null){
                var task = Task(
                    todo: content!,
                    timeStamp: DateTime.now(),
                    done: false);
                _box!.add(task.toMap());
              }
              setState(() {
                Navigator.pop(context);
              });
            },
            onChanged: (value) {
              setState(() {
                content = value;
              });
            },
          ),
        );
      },
    );
  }
}