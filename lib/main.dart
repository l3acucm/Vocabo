import 'package:flutter/material.dart';
import '../screens/folders_screen.dart';
import '../database/sample_data.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SampleData.populateDatabase();
  runApp(const QuizletAnalogApp());
}

class QuizletAnalogApp extends StatelessWidget {
  const QuizletAnalogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quizlet Analog',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const FoldersScreen(),
    );
  }
}