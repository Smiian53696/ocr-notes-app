import 'package:flutter/material.dart';

import '../../data/local/notes_repository.dart';
import '../../data/models/note_model.dart';
import '../../data/remote/node_translate_api.dart';

class EditNoteScreen extends StatefulWidget { //Dostaję całą notatkę z listy (żeby od razu mieć id + teksty)
  final NoteModel note;

  const EditNoteScreen({super.key, required this.note});

  @override
  State<EditNoteScreen> createState() => _EditNoteScreenState();
}

class _EditNoteScreenState extends State<EditNoteScreen> {
// Adres mojego lokalnego API (Node.js) do tłumaczenia
  static const String _baseUrl = 'http://192.168.1.143:5050';
// Repozytorium do zapisu/odczytu notatek w Hive
  final NotesRepository _repo = NotesRepository();
  late final NodeTranslateApi _api; // Klasa do komunikacji z API tłumaczenia
//Kontrolery do pól tekstowych żeby łatwo pobierać i podmieniać tekst
  late final TextEditingController _originalCtrl;
  late final TextEditingController _translatedCtrl;
// Flagi na UI:
  bool _saving = false; //blokowanie kliknięcia podczas zapisu
  bool _translating = false;//blokownie kliknięcia podczas tłumaczenia

  @override
  void initState() {
    super.initState();
    _api = NodeTranslateApi(_baseUrl); //Inicjalizacja klienta API z adresem serwera
// Startowo wstawiam aktualny tekst z notatki do pól edycji
    _originalCtrl = TextEditingController(text: widget.note.originalText);
    _translatedCtrl = TextEditingController(text: widget.note.translatedText);
  }

  @override
  void dispose() { //kontrolery trzeba zwalniać, żeby nie było wycieków pamięci!!!!!!
    _originalCtrl.dispose();
    _translatedCtrl.dispose();
    super.dispose();
  }
// Tłumaczenie ponownie po zmianie tekstu oryginalnego
  Future<void> _translateAgain() async {
    final original = _originalCtrl.text.trim();
    //biorę tekst z pola -> wysyłam do API -> wynik wpisuję do pola Translated
    if (original.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Original text is empty')),
      );
      return;
    }

    setState(() => _translating = true);

    try { // Wywołanie API (Node.js -> OpenAI) i pobranie tłumaczenia
      final translated = await _api.translatePlToEn(original);
      if (!mounted) return;

      _translatedCtrl.text = translated.trim();  // Wstawiam wynik do pola tłumaczenia

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Translated ✅')),
      );
    } catch (e) { // W razie błędu pokazuję krótką informację na ekranie
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Translate error: $e')),
      );
    } finally {
      if (mounted) setState(() => _translating = false);
    }
  }
// Zapis zmian do lokalnej bazy (Hive)
  Future<void> _save() async {
    final original = _originalCtrl.text.trim();
    final translated = _translatedCtrl.text.trim();
    // Minimalna walidacja  nie chcę zapisywać kompletnie pustej notatki;;;
    if (original.isEmpty && translated.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Text cannot be empty')),
      );
      return;
    }

    setState(() => _saving = true);
// Tworzę nowy obiekt z tym samym id i tą samą datą utworzenia
    final updated = NoteModel(
      id: widget.note.id,
      originalText: original,
      translatedText: translated,
      createdAt: widget.note.createdAt,
    );

    await _repo.update(updated); // Zapis do Hive

    if (!mounted) return;
    setState(() => _saving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved ✅')),
    );
// Wracam do listy i przekazuję true, żeby odświeżyć dane
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final busy = _saving || _translating;
// Jeśli coś trwa (zapis/tłumaczenie) blokuję przyciski
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit note'),
        actions: [
          TextButton(
            onPressed: busy ? null : _save,
            child: const Text('Save'),
          ),
        ],
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                const Text(
                  'Original (OCR)',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _originalCtrl,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Original text...',
                  ),
                ),

                const SizedBox(height: 12),

                // Przycisk do ponownego tłumaczenia po zmianach
                FilledButton.icon(
                  onPressed: busy ? null : _translateAgain,
                  icon: const Icon(Icons.translate),
                  label: Text(_translating ? 'Translating...' : 'Translate again (PL → EN)'),
                ),

                const SizedBox(height: 16),

                const Text(
                  'Translated',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _translatedCtrl,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Translated text...',
                  ),
                ),

                const SizedBox(height: 16),
                FilledButton.icon( // Drugi przycisk zapisu na dole
                  onPressed: busy ? null : _save,
                  icon: const Icon(Icons.save),
                  label: Text(_saving ? 'Saving...' : 'Save changes'),
                ),
              ],
            ),
          ),

          if (_translating) // Prosty overlay z loaderem żeby było widać że aplikacja coś robi
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
