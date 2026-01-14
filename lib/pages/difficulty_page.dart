import 'package:flutter/material.dart';
import '../models/difficulty.dart';
import 'game_page.dart';

class DifficultyPage extends StatelessWidget {
  const DifficultyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escolha a dificuldade')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Como você quer jogar?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 14),

            for (final d in Difficulty.values) ...[
              FilledButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GamePage(difficulty: d),
                    ),
                  );
                },
                child: Text(d.label),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}
