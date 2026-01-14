import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config.dart';
import 'auth_service.dart';
import '../models/difficulty.dart';

class VertexAiService {
  final AuthService auth;

  VertexAiService(this.auth);

  Future<Map<String, int>> getAiMove({
    required List<String> board,
    required Difficulty difficulty,
  }) async {

    if (gcpProjectId.startsWith('COLOQUE_')) {
      throw Exception('Configure o gcpProjectId em lib/config.dart');
    }

    final token = await auth.getAccessTokenOrThrow();
    final prompt = _buildPrompt(board, difficulty);


    final url = Uri.parse(
      'https://$gcpLocation-aiplatform.googleapis.com/v1/'
      'projects/$gcpProjectId/locations/$gcpLocation/publishers/google/models/$vertexModel:generateContent',
    );

    final body = {
      "contents": [
        {
          "role": "user",
          "parts": [
            {"text": prompt}
          ]
        }
      ],
      "generationConfig": {
        "temperature": difficulty.temperature,
        "maxOutputTokens": 60
      }
    };

    final resp = await http.post(
      url,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    if (resp.statusCode != 200) {
      throw Exception('Vertex erro ${resp.statusCode}: ${resp.body}');
    }

    final data = jsonDecode(resp.body);
    final text = (data["candidates"][0]["content"]["parts"][0]["text"] as String).trim();
    final jsonStr = _extractJson(text);
    final move = jsonDecode(jsonStr);

    final row = move["row"];
    final col = move["col"];
    if (row is! int || col is! int) {
      throw Exception('Resposta IA inválida: $text');
    }
    if (row < 0 || row > 2 || col < 0 || col > 2) {
      throw Exception('Coordenadas fora do tabuleiro: $text');
    }

    return {"row": row, "col": col};
  }

  String _buildPrompt(List<String> board, Difficulty difficulty) {
    String cell(String v) => v.trim().isEmpty ? '-' : v.trim().toUpperCase();

    final grid = [
      '${cell(board[0])} ${cell(board[1])} ${cell(board[2])}',
      '${cell(board[3])} ${cell(board[4])} ${cell(board[5])}',
      '${cell(board[6])} ${cell(board[7])} ${cell(board[8])}',
    ].join('\n');

    // 👉 AQUI entra o "modo" (dificuldade)
    final style = switch (difficulty) {
      Difficulty.easy =>
      'Jogue como iniciante: pode errar às vezes, não antecipe todas as jogadas e não jogue perfeitamente.',
      Difficulty.medium =>
      'Jogue bem e de forma consistente, mas sem buscar a jogada perfeita em todas as situações.',
      Difficulty.hard =>
      'Jogue no melhor nível possível: maximize suas chances de vitória e evite derrota sempre.',
    };

    return '''
Você é uma IA jogando Jogo da Velha como "O".
O humano é "X". "-" significa vazio.

Dificuldade: ${difficulty.label}
Comportamento esperado:
$style

Tabuleiro atual:
$grid

Responda SOMENTE com JSON no formato:
{"row":0,"col":0}

Regras obrigatórias:
- Escolha apenas células vazias.
- Priorize vitória de O.
- Se não houver vitória imediata, bloqueie vitória de X.
- Caso contrário, escolha uma jogada adequada ao nível de dificuldade.
''';
  }


  String _extractJson(String text) {
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start == -1 || end == -1 || end <= start) return text;
    return text.substring(start, end + 1);
  }
}
