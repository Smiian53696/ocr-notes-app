import 'package:flutter/material.dart';

import '../../data/local/notes_repository.dart';
import '../../data/models/note_model.dart';
import 'edit_note_screen.dart';
import 'scan_screen.dart';
// Główny ekran aplikacji  lista zapisanych notatek
class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  final NotesRepository _repo = NotesRepository(); // Repozytorium do pracy z lokalną bazą danych (Hive)
  late List<NoteModel> _notes; // Lista notatek wyświetlana na ekranie

  @override
  void initState() {
    super.initState();
    // Przy starcie ekranu pobieram wszystkie zapisane notatki z bazy
    _notes = _repo.getAll();
  }
// Odświeżenie listy notatek po zapisie lub edycji
  Future<void> _refresh() async {
    setState(() => _notes = _repo.getAll());
  }

  Future<void> _openScan() async { // Otwiera ekran skanowania (kamera / galeria)
    final saved = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ScanScreen()),
    );

    if (saved == true) {
      await _refresh();
    }
  }
// Otwiera ekran edycji wybranej notatki
  Future<void> _openEdit(NoteModel note) async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditNoteScreen(note: note)),
    );

    if (updated == true) {
      await _refresh();
    }
  }

  Future<void> _deleteNote(String id) async { // Usunięcie notatki z bazy po id
    await _repo.delete(id);
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      floatingActionButton: FloatingActionButton( // Przycisk "+" do dodawania nowej notatki (skan)
        onPressed: _openScan,
        child: const Icon(Icons.add),
      ),
      body: _notes.isEmpty // Jeśli nie ma notatek, pokazuję prosty tekst informacyjny
          ? const Center(child: Text('No notes yet'))
          : ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: _notes.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final n = _notes[i];

          return Card(
            child: ListTile(
              onTap: () => _openEdit(n), // Kliknięcie w notatkę otwiera ekran edycji
              title: Text( // Jako tytuł pokazuję tłumaczenie
                n.translatedText.isNotEmpty
                    ? n.translatedText
                    : n.originalText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text( // Data utworzenia notatki
                n.createdAt.toString(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: IconButton( // Ikona kosza do usuwania notatki
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _deleteNote(n.id),
              ),
            ),
          );
        },
      ),
    );
  }
}
