import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class Task {
  String title;
  String priority;
  DateTime date;
  bool isDone;

  Task({
    required this.title,
    required this.priority,
    required this.date,
    this.isDone = false,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'priority': priority,
        'date': date.toIso8601String(),
        'isDone': isDone,
      };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        title: json['title'],
        priority: json['priority'],
        date: DateTime.parse(json['date']),
        isDone: json['isDone'],
      );
}

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  List<Task> tasks = [];
  String sortType = "None";

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  // ================= LOAD / SAVE =================
  Future<void> saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = tasks.map((t) => jsonEncode(t.toJson())).toList();
    prefs.setStringList("tasks", data);
  }

  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList("tasks");

    if (data != null) {
      setState(() {
        tasks = data.map((e) => Task.fromJson(jsonDecode(e))).toList();
      });
    }
  }

  // ================= ADD TASK =================
  void addTask() {
    String title = "";
    String priority = "Medium";
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Task"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              onChanged: (val) => title = val,
              decoration: const InputDecoration(labelText: "Task Title"),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: priority,
              items: ["High", "Medium", "Low"]
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (val) => priority = val!,
              decoration: const InputDecoration(labelText: "Priority"),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () async {
                DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (picked != null) selectedDate = picked;
              },
              child: const Text("Pick Date"),
            )
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (title.isNotEmpty) {
                setState(() {
                  tasks.add(Task(
                    title: title,
                    priority: priority,
                    date: selectedDate,
                  ));
                });
                saveTasks();
              }
              Navigator.pop(context);
            },
            child: const Text("Add"),
          )
        ],
      ),
    );
  }

  // ================= SORT =================
  void sortTasks(String type) {
    setState(() {
      sortType = type;

      if (type == "Priority") {
        const order = {"High": 1, "Medium": 2, "Low": 3};
        tasks.sort((a, b) =>
            order[a.priority]!.compareTo(order[b.priority]!));
      } else if (type == "Date") {
        tasks.sort((a, b) => a.date.compareTo(b.date));
      }
    });
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        title: const Text("TASKS"),
        backgroundColor: Colors.black,
        actions: [
          PopupMenuButton<String>(
            onSelected: sortTasks,
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: "Priority",
                child: Text("Sort by Priority"),
              ),
              PopupMenuItem(
                value: "Date",
                child: Text("Sort by Date"),
              ),
            ],
          )
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: addTask,
        backgroundColor: Colors.greenAccent,
        child: const Icon(Icons.add, color: Colors.black),
      ),

      body: ListView.builder(
        itemCount: tasks.length,
        itemBuilder: (_, index) {
          final task = tasks[index];

          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),

            // TITLE (safe overflow handling)
            title: Text(
              task.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: task.isDone ? Colors.grey : Colors.white,
                decoration:
                    task.isDone ? TextDecoration.lineThrough : null,
              ),
            ),

            // FIXED SUBTITLE (no overflow risk)
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.priority,
                  style: const TextStyle(color: Colors.grey),
                ),
                Text(
                  task.date.toLocal().toString().split(" ")[0],
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),

            leading: Checkbox(
              value: task.isDone,
              activeColor: Colors.greenAccent,
              onChanged: (val) {
                setState(() {
                  task.isDone = val!;
                });
                saveTasks();
              },
            ),

            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                setState(() {
                  tasks.removeAt(index);
                });
                saveTasks();
              },
            ),
          );
        },
      ),
    );
  }
}