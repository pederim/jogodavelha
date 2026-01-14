import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../services/vertex_ai_service.dart';
import '../services/game_logic.dart';
import '../models/difficulty.dart';

class GamePage extends StatefulWidget {
  final Difficulty difficulty;
  const GamePage({super.key, required this.difficulty});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  final _auth = AuthService();
  late final VertexAiService _vertex = VertexAiService(_auth);
  final _storage = StorageService();

  List<String> _board = List.filled(9, '');
  bool _waitingAi = false;

  Score _score = const Score(userWins: 0, aiWins: 0, draws: 0);
  bool _loadingLocal = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _auth.init();
    final score = await _storage.loadScore();
    if (!mounted) return;
    setState(() {
      _score = score;
      _loadingLocal = false;
    });
  }

  Future<void> _onTapCell(int index) async {
    if (_waitingAi || _loadingLocal) return;
    if (_auth.currentUser == null) {
      _showSnack('Faça login com Google para jogar.');
      return;
    }
    if (_board[index].isNotEmpty) return;

    setState(() {
      _board[index] = 'X';
    });

    final r1 = GameLogic.evaluate(_board);
    if (await _finishIfNeeded(r1)) return;

    setState(() => _waitingAi = true);

    try {
      final move = await _vertex.getAiMove(board: _board, difficulty: widget.difficulty);
      final aiIndex = move["row"]! * 3 + move["col"]!;
      if (_board[aiIndex].isEmpty) {
        setState(() {
          _board[aiIndex] = 'O';
        });
      }
      final r2 = GameLogic.evaluate(_board);
      await _finishIfNeeded(r2);
    } catch (e) {
      _showSnack('Erro na IA: $e');
    } finally {
      if (mounted) setState(() => _waitingAi = false);
    }
  }

  Future<bool> _finishIfNeeded(GameResult result) async {
    if (result.winner.isEmpty) return false;

    String msg;
    Score newScore = _score;
    if (result.winner == 'X') {
      msg = 'Você venceu!';
      newScore = _score.copyWith(userWins: _score.userWins + 1);
    } else if (result.winner == 'O') {
      msg = 'A IA venceu!';
      newScore = _score.copyWith(aiWins: _score.aiWins + 1);
    } else {
      msg = 'Empate!';
      newScore = _score.copyWith(draws: _score.draws + 1);
    }

    setState(() => _score = newScore);
    await _storage.saveScore(newScore);
    await _storage.addHistory(msg);

    if (!mounted) return true;
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Fim de jogo'),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _resetBoard();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
    return true;
  }

  void _resetBoard() {
    setState(() {
      _board = List.filled(9, '');
    });
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _login() async {
    try {
      await _auth.signIn();
      if (!mounted) return;
      setState(() {});
      _showSnack('Logado como ${_auth.currentUser!.email}');
    } catch (e) {
      _showSnack('Falha no login: $e');
    }
  }

  Future<void> _logout() async {
    await _auth.signOut();
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text('Jogo da Velha (${widget.difficulty.label})'),
        actions: [
          IconButton(
            tooltip: 'Estatísticas',
            onPressed: () => Navigator.of(context).pushNamed('/stats'),
            icon: const Icon(Icons.bar_chart),
          ),
        ],
      ),
      body: _loadingLocal
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _Header(
                        userEmail: user?.email,
                        onLogin: _login,
                        onLogout: _logout,
                      ),
                      const SizedBox(height: 12),
                      _ScoreRow(score: _score),
                      const SizedBox(height: 16),
                      Expanded(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: GridView.builder(
                            itemCount: 9,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                            ),
                            itemBuilder: (context, i) => _Cell(
                              value: _board[i],
                              onTap: () => _onTapCell(i),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              onPressed: _waitingAi ? null : _resetBoard,
                              child: const Text('Reiniciar'),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
                if (_waitingAi) const _BlockingLoader(message: 'Aguardando IA...'),
              ],
            ),
    );
  }
}

class _Header extends StatelessWidget {
  final String? userEmail;
  final VoidCallback onLogin;
  final VoidCallback onLogout;

  const _Header({
    required this.userEmail,
    required this.onLogin,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.account_circle, size: 36),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                userEmail == null ? 'Não logado' : userEmail!,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 10),
            if (userEmail == null)
              OutlinedButton.icon(
                onPressed: onLogin,
                icon: const Icon(Icons.login),
                label: const Text('Entrar'),
              )
            else
              OutlinedButton.icon(
                onPressed: onLogout,
                icon: const Icon(Icons.logout),
                label: const Text('Sair'),
              ),
          ],
        ),
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final Score score;
  const _ScoreRow({required this.score});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Pill(label: 'Você', value: score.userWins.toString()),
        const SizedBox(width: 8),
        _Pill(label: 'IA', value: score.aiWins.toString()),
        const SizedBox(width: 8),
        _Pill(label: 'Empates', value: score.draws.toString()),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final String value;
  const _Pill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Column(
            children: [
              Text(label, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 4),
              Text(value, style: Theme.of(context).textTheme.headlineSmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  final String value;
  final VoidCallback onTap;
  const _Cell({required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
        child: Center(
          child: Text(
            value,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}

class _BlockingLoader extends StatelessWidget {
  final String message;
  const _BlockingLoader({required this.message});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black45,
      child: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(width: 12),
                Text(message),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
