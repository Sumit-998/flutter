import 'package:flutter/material.dart';
import 'tasks_screen.dart';
import 'pomodoro_screen.dart';

class MainScreen extends StatefulWidget {
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  final List<Widget> screens = [
    TasksScreen(),
    PomodoroScreen(),
    Center(
      child: Text(
        "Notes (Coming Soon)",
        style: TextStyle(color: Colors.white),
      ),
    ),
  ];

  void onItemTapped(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[selectedIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: onItemTapped,
        backgroundColor: Color(0xFF13161E),
        selectedItemColor: Color(0xFFF0A500),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,

        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.check_circle_outline),
            label: "Tasks",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.timer_outlined),
            label: "Pomodoro",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notes),
            label: "Notes",
          ),
        ],
      ),
    );
  }
}