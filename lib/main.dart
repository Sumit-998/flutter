import 'package:flutter/material.dart';
import 'theme/app_theme.dart';

// Screens
import 'screens/tasks_screen.dart';
import 'screens/pomodoro_screen.dart';
import 'screens/notes_screen.dart';

void main() {
  runApp(const ProductivityApp());
}

class ProductivityApp extends StatelessWidget {
  const ProductivityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Productivity Suite',
      theme: AppTheme.darkTheme,
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  // ✅ FIXED SCREENS LIST (no const on Pomodoro)
  final List<Widget> screens = [
    const TasksScreen(),
    PomodoroScreen(),
    const NotesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // ================= SIDEBAR =================
          Container(
            width: 230,
            color: Colors.black,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),

                // APP TITLE
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    "PRODUCTIVITY",
                    style: TextStyle(
                      color: AppTheme.accent,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          color: Color(0x6600FF41),
                          blurRadius: 10,
                        )
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                navItem("Tasks", 0),
                navItem("Pomodoro", 1),
                navItem("Notes", 2),
              ],
            ),
          ),

          // ================= MAIN CONTENT =================
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF000000),
                    Color(0xFF050A05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: screens[selectedIndex],
            ),
          ),
        ],
      ),
    );
  }

  // ================= NAV ITEM =================
  Widget navItem(String title, int index) {
    bool isActive = selectedIndex == index;

    return InkWell(
      onTap: () {
        setState(() {
          selectedIndex = index;
        });
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: isActive
              ? AppTheme.accent.withOpacity(0.1)
              : Colors.transparent,
          border: Border(
            left: BorderSide(
              color: isActive ? AppTheme.accent : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isActive
                ? AppTheme.accent
                : AppTheme.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}