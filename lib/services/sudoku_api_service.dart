import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

enum SudokuDifficulty {
  easy('easy', 'Facile'),
  medium('medium', 'Moyen'),
  hard('hard', 'Difficile');

  final String apiValue;
  final String label;

  const SudokuDifficulty(this.apiValue, this.label);
}

class SudokuPuzzleData {
  final List<List<int>> puzzle;
  final List<List<int>> solution;

  const SudokuPuzzleData({
    required this.puzzle,
    required this.solution,
  });
}

class SudokuApiService {
  static const String _baseUrl = 'https://api.api-ninjas.com/v1/sudokugenerate';

  Future<SudokuPuzzleData> fetchPuzzle(SudokuDifficulty difficulty) async {
    final apiKey = dotenv.env['API_NINJAS_KEY'] ?? '';
    if (apiKey.isEmpty) {
      throw Exception('Clé API manquante dans le fichier .env');
    }

    final uri = Uri.parse('$_baseUrl?difficulty=${difficulty.apiValue}');
    final response = await http.get(
      uri,
      headers: {'X-Api-Key': apiKey},
    );

    if (response.statusCode != 200) {
      throw Exception('Erreur API (${response.statusCode}) : impossible de générer une grille.');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final rawPuzzle = data['puzzle'] as List<dynamic>;
    final rawSolution = data['solution'] as List<dynamic>;

    final puzzle = rawPuzzle
        .map((row) => (row as List<dynamic>).map((v) => (v as int?) ?? 0).toList())
        .toList();

    final solution = rawSolution
        .map((row) => (row as List<dynamic>).map((v) => (v as int?) ?? 0).toList())
        .toList();

    return SudokuPuzzleData(
      puzzle: puzzle,
      solution: solution,
    );
  }
}
