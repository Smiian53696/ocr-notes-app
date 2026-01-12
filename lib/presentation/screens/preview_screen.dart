import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../data/local/notes_repository.dart';
import '../../data/models/note_model.dart';
import '../../data/remote/node_translate_api.dart';

// Ekran podglądu po OCR
class PreviewScreen extends StatefulWidget {// Tekst z OCR przekazuję z poprzedniego ekranu (ScanScreen)
  final String originalText;

  const PreviewScreen({super.key, required this.originalText});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  // Adres serwera Node.js (API do tłumaczenia)
  static const String _baseUrl = 'http://192.168.1.143:5050';

  late final NodeTranslateApi _api; // Klient do API Dio  wysyła tekst na translate i odbiera wynik
  final NotesRepository _notesRepo = NotesRepository(); // Repozytorium do zapisywania notatek w Hive
  final Uuid _uuid = const Uuid(); // Generuję unikalne ID notatki

  bool _isTranslating = false;// Flaga do loadera w UI podczas tłumaczenia

// Wynik tłumaczenia oraz ewentualny błąd
  String? _translated;
  String? _error;

  @override
  void initState() {
    super.initState();
    _api = NodeTranslateApi(_baseUrl); // Inicjalizuję API raz przy starcie ekranu
  }
// Funkcja wywoływana po kliknięciu "Translate"
  Future<void> _translate() async {// Bierze tekst z OCR -> wysyła do API -> zapisuje wynik do _translated
    final text = widget.originalText.trim();

    if (text.isEmpty) { //walidacja żeby nie wysyłać pustego tekstu do API
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No text to translate')),
      );
      return;
    }
// Resetuję stan pokazuję loader, czyszczę błąd i poprzedni wynik
    setState(() {
      _isTranslating = true;
      _error = null;
      _translated = null;
    });

    try { // Wywołanie API (Node.js -> OpenAI)
      final translated = await _api.translatePlToEn(text);

      if (!mounted) return;
      setState(() => _translated = translated.trim());
    } catch (e) { // Jeśli API zwróci błąd albo jest problem z siecią, zapisuję go do UI
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isTranslating = false); // Zdejmuję loader niezależnie od wyniku
    }
  }

  // Zapis notatki do bazy Hive

  Future<void> _saveNote() async {
    final original = widget.originalText.trim();
    final translated = (_translated ?? '').trim();

    if (original.isEmpty || translated.isEmpty) { // Nie zapisuję notatki, jeśli nie ma tłumaczenia (żeby nie zapisywać pustych danych)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Translate first, then save')),
      );
      return;
    }
// Tworzę obiekt notatki + data utworzenia
    final note = NoteModel(
      id: _uuid.v4(),
      originalText: original,
      translatedText: translated,
      createdAt: DateTime.now(),
    );
// Zapis w Hive przez repozytorium
    await _notesRepo.add(note);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Note saved ✅')),
    );

    Navigator.pop(context, true); // Wracam do listy i przekazuję true żeby lista się odświeżyła
  }

  @override
  Widget build(BuildContext context) {
    final original = widget.originalText.trim();

    return Scaffold(
      appBar: AppBar(title: const Text('Preview')),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Original (OCR)',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container( // Pole z tekstem rozpoznanym z obrazu
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black12),
                ),
                child: SelectableText(
                  original.isEmpty ? 'No text recognized.' : original,
                ),
              ),
              const SizedBox(height: 16),
// Przycisk tłumaczenia  blokuję go podczas działania
              FilledButton.icon(
                onPressed: _isTranslating ? null : _translate,
                icon: const Icon(Icons.translate),
                label: Text(_isTranslating
                    ? 'Translating...'
                    : 'Translate (PL → EN)'),
              ),

              const SizedBox(height: 16),
              const Text('Translated',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
// Jeśli jest błąd pokazuję błąd, inaczej pokazuję wynik lub podpowiedź
              if (_error != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                  ),
                  child: Text(_error!,
                      style: const TextStyle(color: Colors.red)),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.black12),
                  ),
                  child: SelectableText(
                    (_translated == null || _translated!.isEmpty)
                        ? 'Press Translate to get result.'
                        : _translated!,
                  ),
                ),
// Przycisk zapisu pokazuję dopiero, gdy tłumaczenie istnieje
              if (_translated != null && _translated!.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _saveNote,
                  icon: const Icon(Icons.save),
                  label: const Text('Save note'),
                ),
              ],
            ],
          ),

          if (_isTranslating) //overlay podczas tłumaczenia
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
