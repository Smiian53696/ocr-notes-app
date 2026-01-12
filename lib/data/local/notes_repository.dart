import 'package:hive/hive.dart';
import '../models/note_model.dart';
//warstwa do pracy z bazą Hive
class NotesRepository {
  static const String boxName = 'notes';
// Hive.box(boxName) zwraca już otwarty box (otwieram go w main.dart).
// Getter żeby nie powtarzać tego w każdej metodzie.
  Box get _box => Hive.box(boxName);

  Future<void> add(NoteModel note) async { // Zapis nowej notatki
    await _box.put(note.id, note.toMap());
  }

  Future<void> update(NoteModel note) async { // Aktualizacja istniejącej notatki
    await _box.put(note.id, note.toMap());
  }
// Pobranie wszystkich notatek do listy
  List<NoteModel> getAll() {
    final notes = _box.values
        .map((e) => NoteModel.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();

    notes.sort((a, b) => b.createdAt.compareTo(a.createdAt)); // sortuję malejąco po dacie żeby najnowsze notatki były na górze listy
    return notes;
  }

  NoteModel? getById(String id) { // Pobranie jednej notatki po id
    final v = _box.get(id);
    if (v == null) return null;
    return NoteModel.fromMap(Map<String, dynamic>.from(v as Map));
  }

  Future<void> delete(String id) async { // Usuwanie notatki po id (klucz w Hive)
    await _box.delete(id);
  }
}
