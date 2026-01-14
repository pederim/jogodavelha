enum Difficulty {
  easy,
  medium,
  hard;

  String get label {
    switch (this) {
      case Difficulty.easy:
        return 'Fácil';
      case Difficulty.medium:
        return 'Médio';
      case Difficulty.hard:
        return 'Difícil';
    }
  }

  double get temperature {
    switch (this) {
      case Difficulty.easy:
        return 0.6;   // mais “solto”
      case Difficulty.medium:
        return 0.3;
      case Difficulty.hard:
        return 0.1;   // mais determinístico
    }
  }
}
