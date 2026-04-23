import 'dart:async';
import 'package:flutter/material.dart';

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  int studyMinutes = 25;
  int breakMinutes = 5;

  int currentTime = 1500;
  bool isRunning = false;
  bool isStudy = true;

  int cycles = 0;
  Timer? timer;

  // ================= TIMER =================
  void startTimer() {
    if (isRunning) return;

    isRunning = true;

    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (currentTime > 0) {
        setState(() => currentTime--);
      } else {
        setState(() {
          if (isStudy) {
            isStudy = false;
            currentTime = breakMinutes * 60;
          } else {
            isStudy = true;
            currentTime = studyMinutes * 60;
            cycles++;
          }
        });
      }
    });
  }

  void pauseTimer() {
    timer?.cancel();
    isRunning = false;
  }

  void resetTimer() {
    timer?.cancel();
    setState(() {
      isRunning = false;
      isStudy = true;
      currentTime = studyMinutes * 60;
      cycles = 0;
    });
  }

  // ================= FORMAT =================
  String formatTime(int seconds) {
    int m = seconds ~/ 60;
    int s = seconds % 60;
    return "${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}";
  }

  // ================= PROGRESS =================
  int get totalTime => isStudy ? studyMinutes * 60 : breakMinutes * 60;

  double get progress =>
      totalTime == 0 ? 0 : currentTime / totalTime;

  // ================= SETTINGS =================
  void openSettings() {
    TextEditingController studyCtrl =
        TextEditingController(text: studyMinutes.toString());
    TextEditingController breakCtrl =
        TextEditingController(text: breakMinutes.toString());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF111411),
        title: const Text(
          "Pomodoro Settings",
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: studyCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: "Study Minutes",
                labelStyle: TextStyle(color: Colors.greenAccent),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: breakCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: "Break Minutes",
                labelStyle: TextStyle(color: Colors.greenAccent),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                studyMinutes = int.tryParse(studyCtrl.text) ?? 25;
                breakMinutes = int.tryParse(breakCtrl.text) ?? 5;
                resetTimer();
              });
              Navigator.pop(context);
            },
            child: const Text(
              "Save",
              style: TextStyle(color: Colors.greenAccent),
            ),
          )
        ],
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        title: const Text("POMODORO"),
        backgroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: openSettings,
          )
        ],
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ================= MODE =================
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    transitionBuilder: (child, animation) {
                      return ScaleTransition(
                        scale: animation,
                        child: FadeTransition(
                            opacity: animation, child: child),
                      );
                    },
                    child: Text(
                      isStudy ? "FOCUS" : "BREAK",
                      key: ValueKey(isStudy),
                      style: const TextStyle(
                        color: Colors.greenAccent,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // ================= TIMER =================
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 500),
                    builder: (context, value, _) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 220,
                            height: 220,
                            child: CircularProgressIndicator(
                              value: value,
                              strokeWidth: 8,
                              backgroundColor: Colors.white12,
                              valueColor:
                                  const AlwaysStoppedAnimation(
                                      Colors.greenAccent),
                            ),
                          ),
                          Text(
                            formatTime(currentTime),
                            style: const TextStyle(
                              fontSize: 42,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 30),

                  Text(
                    "Cycles: $cycles",
                    style: const TextStyle(color: Colors.grey),
                  ),

                  const SizedBox(height: 40),

                  // ================= CONTROLS =================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: startTimer,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.greenAccent,
                        ),
                        child: const Text(
                          "Start",
                          style: TextStyle(color: Colors.black),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: pauseTimer,
                        child: const Text("Pause"),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: resetTimer,
                        child: const Text("Reset"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}