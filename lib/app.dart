import 'package:flutter/material.dart';
import 'presentation/screens/notes_list_screen.dart';
// Główna klasa aplikacji
class OcrNotesApp extends StatelessWidget {
  const OcrNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OCR Notes', // Tytuł aplikacji
      debugShowCheckedModeBanner: false,// Wyłączam banner DEBUG
      theme: ThemeData(useMaterial3: true),// Używam Material 3 dla nowoczesnego wyglądu
      home: const NotesListScreen(), // Ekran startowy aplikacji
    );
  }
}
