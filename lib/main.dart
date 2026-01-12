import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'data/local/notes_repository.dart';
import 'presentation/screens/notes_list_screen.dart';
//Główna funkcja aplikacj
//tutaj inicjalizuję Fluttera oraz lokalną bazę danych Hive
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();//Zapewnia poprawną inicjalizację przed użyciem async (Hive)

  await Hive.initFlutter(); //Inicjalizacja Hive dla Fluttera
  await Hive.openBox(NotesRepository.boxName);//Otwieram box z notatkami przy starcie aplikacji
//uruchamiam aplikację
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {//odpowiada za konfigurację MaterialApp i ekran startowy
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, //wyłączam banner DEBUG żeby aplikacja wyglądała bardziej profesjonalnie
      title: 'OCR Notes', //nazwa aplikacji
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const NotesListScreen(),
    );
  }
}
