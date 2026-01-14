import 'package:flutter/material.dart';
import 'pages/difficulty_page.dart';
import 'pages/stats_page.dart';

void main() {
  runApp(const TicTacToeApp());
}

class TicTacToeApp extends StatelessWidget {
  const TicTacToeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jogo da Velha (Vertex AI)',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      routes: {
        '/': (_) => const DifficultyPage(),
        '/stats': (_) => const StatsPage(),
      },
    );
  }
}
