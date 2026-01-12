//Model danych notatk
class NoteModel {
  final String id;
  final String originalText; //Tekst rozpoznany przez OCR (oryginalny)
  final String translatedText; //tekst po tłumaczeniu (PL -> EN)
  final DateTime createdAt; //Data utworzenia notatki
// Konstruktor modelu
  NoteModel({
    required this.id,
    required this.originalText,
    required this.translatedText,
    required this.createdAt,
  });
// Zamiana obiektu NoteModel na Map<String, dynamic>
  Map<String, dynamic> toMap() => {
    'id': id,
    'originalText': originalText,
    'translatedText': translatedText,
    'createdAt': createdAt.toIso8601String(),
  };
  // Factory constructor do odtworzenia obiektu z Mapy
  factory NoteModel.fromMap(Map<String, dynamic> map) {
    return NoteModel(
      id: map['id'] as String,
      originalText: map['originalText'] as String,
      translatedText: map['translatedText'] as String,
      // Konwersja String -> DateTime
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
