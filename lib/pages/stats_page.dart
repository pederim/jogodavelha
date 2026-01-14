import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  final _storage = StorageService();

  Score _score = const Score(userWins: 0, aiWins: 0, draws: 0);
  List<String> _history = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await _storage.loadScore();
    final h = await _storage.loadHistory();
    if (!mounted) return;
    setState(() {
      _score = s;
      _history = h;
      _loading = false;
    });
  }

  Future<void> _reset() async {
    await _storage.resetAll();
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Placar e histórico zerados.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Estatísticas')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(child: _Stat(label: 'Vitórias (Você)', value: _score.userWins)),
                          Expanded(child: _Stat(label: 'Vitórias (IA)', value: _score.aiWins)),
                          Expanded(child: _Stat(label: 'Empates', value: _score.draws)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: _reset,
                          icon: const Icon(Icons.delete_forever),
                          label: const Text('Zerar placar/histórico'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Histórico', style: Theme.of(context).textTheme.titleMedium),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: _history.isEmpty
                        ? const Center(child: Text('Nenhuma partida registrada ainda.'))
                        : ListView.separated(
                            itemCount: _history.length,
                            separatorBuilder: (_, __) => const Divider(height: 1),
                            itemBuilder: (_, i) => ListTile(
                              leading: const Icon(Icons.history),
                              title: Text(_history[i]),
                            ),
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final int value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, textAlign: TextAlign.center, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 4),
        Text('$value', style: Theme.of(context).textTheme.headlineSmall),
      ],
    );
  }
}
