import 'package:dio/dio.dart';
// Klasa odpowiedzialna wyłącznie za komunikację z API tłumaczenia
class NodeTranslateApi {
  final Dio _dio;
// Konstruktor przyjmuje baseUrl (adres serwera Node.js)
  NodeTranslateApi(String baseUrl)
      : _dio = Dio(
    BaseOptions( // Adres API http://192.168.0.87:5050
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 90),
      headers: {'Content-Type': 'application/json'},
      validateStatus: (s) => s != null && s >= 200 && s < 300,
    ),
  );
// Metoda do tłumaczenia tekstu z polskiego na angielski
  Future<String> translatePlToEn(String text) async {
    final r = await _dio.post('/translate', data: {'text': text}); // Wysyła POST do endpointu /translate na serwerze Node.js
    final data = r.data;

    if (data is Map && data['translatedText'] is String) {
      return (data['translatedText'] as String).trim();
    }
    // Jeśli coś poszło nie tak rzucam wyjątek do dalszej obsługi w UI

    throw Exception('Unexpected response: $data');
  }
}
