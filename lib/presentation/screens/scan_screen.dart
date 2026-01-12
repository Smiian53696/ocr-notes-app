import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'preview_screen.dart';
// Ekran skanowania użytkownik wybiera zdjęcie z galerii albo robi zdjęcie aparatem
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}
// ImagePicker używam do pobrania zdjęcia z galerii lub z kamery
class _ScanScreenState extends State<ScanScreen> {
  final ImagePicker _picker = ImagePicker();
// Podgląd wybranego zdjęcia na ekranie
  File? _image;
  bool _isProcessing = false; // Flaga żeby nie odpalić OCR kilka razy naraz
// Wybór zdjęcia z galerii
  Future<void> _pickFromGallery() async {
    final xFile = await _picker.pickImage(source: ImageSource.gallery);
    if (xFile == null) return;

    final file = File(xFile.path);
    setState(() => _image = file);
// Po wybraniu zdjęcia od razu uruchamiam OCR i przechodzę dalej
    await _runOcrAndOpenPreview(file);
  }
// Zrobienie zdjęcia aparatem
  Future<void> _takePhoto() async {
    final xFile = await _picker.pickImage(source: ImageSource.camera);
    if (xFile == null) return;

    final file = File(xFile.path);
    setState(() => _image = file);

    await _runOcrAndOpenPreview(file);
  }
// logika OCR:
// 1.biorę plik obrazu
// 2.uruchamiam ML Kit Text Recognition
// 3.przekazuję rozpoznany tekst do PreviewScreen
  Future<void> _runOcrAndOpenPreview(File imageFile) async {
    if (_isProcessing) return;

    setState(() => _isProcessing = true);

    try { // Tworzę InputImage z pliku
      final inputImage = InputImage.fromFile(imageFile);
// Ustawiam skrypt Latin  działa dobrze dla PL/EN
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
// ML Kit przetwarza zdjęcie i zwraca rozpoznany tekst
      final recognized = await recognizer.processImage(inputImage);
      await recognizer.close();  // !!!!!zamykam recognizer, żeby zwolnić zasoby
//sprawdzam żeby nie było błędów gdy użytkownik cofnie ekran w trakcie
      if (!mounted) return;

      // // Otwieram ekran podglądu i czekam na wynik
      final saved = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => PreviewScreen(originalText: recognized.text),
        ),
      );

      // Przekazuję dalej informację do listy notatek
      // jeśli w Preview kliknięto "Save" to wróci true.
      Navigator.pop(context, saved == true);
    } on PlatformException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('OCR error: ${e.message ?? e.code}')),
      );
    } catch (_) {
      if (!mounted) return;  // Zdejmuję loader niezależnie od tego czy OCR się udał
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('OCR error. Try another image.')),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan')),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [ // Duże pole z podglądem zdjęcia
                Expanded(
                  child: Container(
                    width: double.infinity,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: _image == null
                        ? const Text('Pick an image to start OCR')
                        : ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        _image!,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row( // Dwa przyciski: galeria i kamera
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isProcessing ? null : _pickFromGallery,
                        icon: const Icon(Icons.photo),
                        label: const Text('Gallery'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _isProcessing ? null : _takePhoto,
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Camera'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_isProcessing) // Loader na czas OCR, żeby użytkownik widział że aplikacja pracuje
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
