class GameResult {
  final String winner; // 'X', 'O', 'D' draw, '' none
  const GameResult(this.winner);
}

class GameLogic {
  static const winLines = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  static GameResult evaluate(List<String> board) {
    for (final line in winLines) {
      final a = board[line[0]];
      if (a.isEmpty) continue;
      if (a == board[line[1]] && a == board[line[2]]) {
        return GameResult(a);
      }
    }
    final anyEmpty = board.any((c) => c.isEmpty);
    if (!anyEmpty) return const GameResult('D');
    return const GameResult('');
  }
}
