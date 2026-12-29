import 'difficulty.dart';

enum GameStatus { playing, lost, won }

class GameState {
  const GameState({
    required this.difficulty,
    required this.initialBoard,
    required this.currentBoard,
    required this.solution,
    required this.pencilNotes,
    required this.mistakes,
    required this.hintsRemaining,
    required this.elapsedSeconds,
    required this.status,
  });

  final Difficulty difficulty;
  final List<int> initialBoard;
  final List<int> currentBoard;
  final List<int> solution;
  final List<Set<int>> pencilNotes;
  final int mistakes;
  final int hintsRemaining;
  final int elapsedSeconds;
  final GameStatus status;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'difficulty': difficulty.name,
      'initialBoard': initialBoard,
      'currentBoard': currentBoard,
      'solution': solution,
      'pencilNotes': [
        for (final notes in pencilNotes) (notes.toList()..sort()),
      ],
      'mistakes': mistakes,
      'hintsRemaining': hintsRemaining,
      'elapsedSeconds': elapsedSeconds,
      'status': status.name,
    };
  }

  factory GameState.fromJson(Map<String, dynamic> json) {
    final difficultyName = json['difficulty'];
    final difficulty = Difficulty.values.firstWhere(
      (item) => item.name == difficultyName,
      orElse: () => Difficulty.easy,
    );

    final statusName = json['status'];
    final status = GameStatus.values.firstWhere(
      (item) => item.name == statusName,
      orElse: () => GameStatus.playing,
    );

    final initialBoard = _parseBoard(json['initialBoard']);
    final currentBoard = _parseBoard(json['currentBoard']);
    final solution = _parseBoard(json['solution']);
    if (initialBoard == null || currentBoard == null || solution == null) {
      throw const FormatException('Invalid Sudoku board data.');
    }

    final pencilNotes = List<Set<int>>.generate(81, (_) => <int>{});
    final notesRaw = json['pencilNotes'];
    if (notesRaw is List) {
      final limit = notesRaw.length < 81 ? notesRaw.length : 81;
      for (int i = 0; i < limit; i++) {
        final notes = notesRaw[i];
        if (notes is List) {
          for (final value in notes) {
            if (value is int && value >= 1 && value <= 9) {
              pencilNotes[i].add(value);
            }
          }
        }
      }
    }

    final mistakesRaw = _parseInt(json['mistakes'], 0);
    final hintsRaw = _parseInt(json['hintsRemaining'], 1);
    final elapsedRaw = _parseInt(json['elapsedSeconds'], 0);

    final mistakes = mistakesRaw < 0 ? 0 : (mistakesRaw > 3 ? 3 : mistakesRaw);
    final hintsRemaining = hintsRaw <= 0 ? 0 : 1;

    return GameState(
      difficulty: difficulty,
      initialBoard: initialBoard,
      currentBoard: currentBoard,
      solution: solution,
      pencilNotes: pencilNotes,
      mistakes: mistakes,
      hintsRemaining: hintsRemaining,
      elapsedSeconds: elapsedRaw < 0 ? 0 : elapsedRaw,
      status: status,
    );
  }

  static List<int>? _parseBoard(dynamic value) {
    if (value is! List || value.length != 81) return null;
    final board = <int>[];
    for (final item in value) {
      if (item is! int || item < 0 || item > 9) return null;
      board.add(item);
    }
    return board;
  }

  static int _parseInt(dynamic value, int fallback) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return fallback;
  }
}
