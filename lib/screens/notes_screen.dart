import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<String> notes = [];

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  // ================= LOAD / SAVE =================
  Future<void> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      notes = prefs.getStringList('notes') ?? [];
    });
  }

  Future<void> saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('notes', notes);
  }

  // ================= PICK + COPY FILE =================
  Future<void> pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();

    if (result == null || result.files.single.path == null) return;

    String originalPath = result.files.single.path!;
    File originalFile = File(originalPath);

    final appDir = await getApplicationDocumentsDirectory();
    final fileName = result.files.single.name;

    final newFile = await originalFile.copy('${appDir.path}/$fileName');

    setState(() {
      notes.add(newFile.path);
    });

    await saveNotes();
  }

  // ================= DELETE FILE =================
  Future<void> deleteFile(int index) async {
    String path = notes[index];

    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}

    setState(() {
      notes.removeAt(index);
    });

    await saveNotes();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        title: const Text("NOTES"),
        backgroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.upload_file),
            onPressed: pickFile,
          )
        ],
      ),

      body: notes.isEmpty
          ? const Center(
              child: Text(
                "No notes uploaded",
                style: TextStyle(color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: notes.length,
              itemBuilder: (context, index) {
                String path = notes[index];
                String name = path.split('/').last;

                return ListTile(
                  title: Text(
                    name,
                    style: const TextStyle(color: Colors.white),
                  ),

                  subtitle: Text(
                    "Stored locally",
                    style: const TextStyle(color: Colors.grey),
                  ),

                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => deleteFile(index),
                  ),
                );
              },
            ),
    );
  }
}