import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class Score {
  final int userWins;
  final int aiWins;
  final int draws;

  const Score({required this.userWins, required this.aiWins, required this.draws});

  Score copyWith({int? userWins, int? aiWins, int? draws}) => Score(
        userWins: userWins ?? this.userWins,
        aiWins: aiWins ?? this.aiWins,
        draws: draws ?? this.draws,
      );

  Map<String, dynamic> toJson() => {
        'userWins': userWins,
        'aiWins': aiWins,
        'draws': draws,
      };

  static Score fromJson(Map<String, dynamic> json) => Score(
        userWins: (json['userWins'] ?? 0) as int,
        aiWins: (json['aiWins'] ?? 0) as int,
        draws: (json['draws'] ?? 0) as int,
      );
}

class StorageService {
  static const _scoreKey = 'score';
  static const _historyKey = 'history';

  Future<Score> loadScore() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(_scoreKey);
    if (str == null) return const Score(userWins: 0, aiWins: 0, draws: 0);
    return Score.fromJson(jsonDecode(str));
  }

  Future<void> saveScore(Score score) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_scoreKey, jsonEncode(score.toJson()));
  }

  Future<List<String>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_historyKey) ?? <String>[];
  }

  Future<void> addHistory(String entry) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_historyKey) ?? <String>[];
    list.insert(0, entry);
    await prefs.setStringList(_historyKey, list);
  }

  Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_scoreKey);
    await prefs.remove(_historyKey);
  }
}
