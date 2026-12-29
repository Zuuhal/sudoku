import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/difficulty.dart';
import '../models/game_state.dart';
import '../services/storage_service.dart';
import '../services/sudoku_generator.dart';

enum HintOutcome { used, noEmptyCellSelected, unavailable }

class _UndoMove {
  const _UndoMove({
    required this.index,
    required this.previousValue,
    required this.previousNotes,
  });

  final int index;
  final int previousValue;
  final Set<int> previousNotes;
}

class GameController extends ChangeNotifier {
  GameController({required StorageService storage}) : _storage = storage {
    _bestTimes = _storage.loadBestTimes();
  }

  final StorageService _storage;

  Difficulty _difficulty = Difficulty.easy;
  List<int> _initialBoard = List<int>.filled(81, 0);
  List<int> _currentBoard = List<int>.filled(81, 0);
  List<int> _solution = List<int>.filled(81, 0);
  List<Set<int>> _pencilNotes = List<Set<int>>.generate(81, (_) => <int>{});
  int _mistakes = 0;
  int _hintsRemaining = 1;
  int _elapsedSeconds = 0;
  GameStatus _status = GameStatus.playing;
  bool _isPaused = false;
  int? _selectedIndex;
  bool _isPencilMode = false;
  bool _newBestAchieved = false;
  Map<Difficulty, int> _bestTimes = <Difficulty, int>{};
  final List<_UndoMove> _undoStack = <_UndoMove>[];
  final Set<int> _flashingIndices = <int>{};
  Timer? _timer;
  Timer? _flashTimer;

  Difficulty get difficulty => _difficulty;

  List<int> get initialBoard => _initialBoard;

  List<int> get currentBoard => _currentBoard;

  List<int> get solution => _solution;

  int get mistakes => _mistakes;

  int get hintsRemaining => _hintsRemaining;

  int get elapsedSeconds => _elapsedSeconds;

  GameStatus get status => _status;

  bool get isPaused => _isPaused;

  int? get selectedIndex => _selectedIndex;

  bool get isPencilMode => _isPencilMode;

  bool get newBestAchieved => _newBestAchieved;

  int? get bestSeconds => _bestTimes[_difficulty];

  bool get isActive => _status == GameStatus.playing && !_isPaused;

  bool get canUndo => _undoStack.isNotEmpty;

  Set<int> get flashingIndices => _flashingIndices;

  Set<int> notesAt(int index) => _pencilNotes[index];

  bool get canErase {
    if (!isActive) return false;
    final index = _selectedIndex;
    if (index == null || _isLocked(index)) return false;
    return _currentBoard[index] != 0 || _pencilNotes[index].isNotEmpty;
  }

  int remainingCount(int digit) {
    var placed = 0;
    for (var index = 0; index < 81; index++) {
      if (_solution[index] == digit && _currentBoard[index] == digit) {
        placed++;
      }
    }
    return 9 - placed;
  }

  void startNewGame(Difficulty difficulty, GeneratedPuzzle puzzle) {
    _stopTimer();
    _flashTimer?.cancel();
    _difficulty = difficulty;
    _initialBoard = List<int>.from(puzzle.puzzle);
    _currentBoard = List<int>.from(puzzle.puzzle);
    _solution = List<int>.from(puzzle.solution);
    _pencilNotes = List<Set<int>>.generate(81, (_) => <int>{});
    _mistakes = 0;
    _hintsRemaining = 1;
    _elapsedSeconds = 0;
    _status = GameStatus.playing;
    _isPaused = false;
    _selectedIndex = null;
    _isPencilMode = false;
    _newBestAchieved = false;
    _undoStack.clear();
    _flashingIndices.clear();
    _persistActiveGame();
    notifyListeners();
  }

  void restore(GameState state) {
    _stopTimer();
    _flashTimer?.cancel();
    _difficulty = state.difficulty;
    _initialBoard = List<int>.from(state.initialBoard);
    _currentBoard = List<int>.from(state.currentBoard);
    _solution = List<int>.from(state.solution);
    _pencilNotes = List<Set<int>>.generate(81, (index) {
      if (index < state.pencilNotes.length) {
        return Set<int>.from(state.pencilNotes[index]);
      }
      return <int>{};
    });
    _mistakes = state.mistakes;
    _hintsRemaining = state.hintsRemaining;
    _elapsedSeconds = state.elapsedSeconds;
    _status = state.status;
    _isPaused = false;
    _selectedIndex = null;
    _isPencilMode = false;
    _newBestAchieved = false;
    _undoStack.clear();
    _flashingIndices.clear();
    notifyListeners();
  }

  void restartCurrentPuzzle() {
    _stopTimer();
    _flashTimer?.cancel();
    _currentBoard = List<int>.from(_initialBoard);
    _pencilNotes = List<Set<int>>.generate(81, (_) => <int>{});
    _mistakes = 0;
    _hintsRemaining = 1;
    _elapsedSeconds = 0;
    _status = GameStatus.playing;
    _isPaused = false;
    _selectedIndex = null;
    _isPencilMode = false;
    _newBestAchieved = false;
    _undoStack.clear();
    _flashingIndices.clear();
    _startTimer();
    _persistActiveGame();
    notifyListeners();
  }

  void enterScreen() {
    if (_status == GameStatus.playing && !_isPaused) {
      _startTimer();
    }
  }

  void selectCell(int index) {
    if (!isActive) return;
    if (index < 0 || index >= 81) return;
    _selectedIndex = index;
    notifyListeners();
  }

  void inputDigit(int digit) {
    if (!isActive) return;
    if (digit < 1 || digit > 9) return;
    final index = _selectedIndex;
    if (index == null) return;
    if (remainingCount(digit) == 0) return;

    if (_isPencilMode) {
      _toggleNote(index, digit);
    } else {
      _placeDigit(index, digit);
    }
  }

  void togglePencilMode() {
    if (!isActive) return;
    _isPencilMode = !_isPencilMode;
    notifyListeners();
  }

  void undo() {
    if (!isActive || _undoStack.isEmpty) return;
    final move = _undoStack.removeLast();
    _currentBoard[move.index] = move.previousValue;
    _pencilNotes[move.index] = Set<int>.from(move.previousNotes);
    _selectedIndex = move.index;
    _persistActiveGame();
    notifyListeners();
  }

  void eraseSelected() {
    if (!canErase) return;
    final index = _selectedIndex!;
    final previousNotes = Set<int>.from(_pencilNotes[index]);
    _undoStack.add(
      _UndoMove(
        index: index,
        previousValue: _currentBoard[index],
        previousNotes: previousNotes,
      ),
    );
    _currentBoard[index] = 0;
    _pencilNotes[index].clear();
    _persistActiveGame();
    notifyListeners();
  }

  HintOutcome useHint() {
    if (!isActive) return HintOutcome.unavailable;
    if (_hintsRemaining <= 0) return HintOutcome.unavailable;
    final index = _selectedIndex;
    if (index == null || _currentBoard[index] != 0) {
      return HintOutcome.noEmptyCellSelected;
    }

    final digit = _solution[index];
    _currentBoard[index] = digit;
    _pencilNotes[index].clear();
    _removeDigitFromPeerNotes(index, digit);
    _hintsRemaining = 0;

    if (_isSolved()) {
      _finishWithVictory();
    } else {
      _persistActiveGame();
    }
    notifyListeners();
    return HintOutcome.used;
  }

  void pauseGame() {
    if (_status != GameStatus.playing || _isPaused) return;
    _isPaused = true;
    _stopTimer();
    _persistActiveGame();
    notifyListeners();
  }

  void resumeGame() {
    if (_status != GameStatus.playing || !_isPaused) return;
    _isPaused = false;
    _startTimer();
    notifyListeners();
  }

  void togglePause() {
    if (_status != GameStatus.playing) return;
    if (_isPaused) {
      resumeGame();
    } else {
      pauseGame();
    }
  }

  Future<void> pauseAndSaveForExit() async {
    _stopTimer();
    if (_status == GameStatus.playing) {
      _isPaused = true;
      notifyListeners();
      await _storage.saveActiveGame(_snapshot());
    } else {
      await _storage.clearActiveGame();
      notifyListeners();
    }
  }

  bool _isLocked(int index) {
    if (_initialBoard[index] != 0) return true;
    final value = _currentBoard[index];
    return value != 0 && value == _solution[index];
  }

  void _toggleNote(int index, int digit) {
    if (_isLocked(index)) return;
    if (_currentBoard[index] != 0) return;

    final previousNotes = Set<int>.from(_pencilNotes[index]);
    _undoStack.add(
      _UndoMove(
        index: index,
        previousValue: _currentBoard[index],
        previousNotes: previousNotes,
      ),
    );

    if (_pencilNotes[index].contains(digit)) {
      _pencilNotes[index].remove(digit);
    } else {
      _pencilNotes[index].add(digit);
    }
    _persistActiveGame();
    notifyListeners();
  }

  void _placeDigit(int index, int digit) {
    if (_isLocked(index)) return;
    final previousValue = _currentBoard[index];
    if (previousValue == digit) return;

    final previousNotes = Set<int>.from(_pencilNotes[index]);
    final isCorrect = digit == _solution[index];

    if (!isCorrect) {
      _undoStack.add(
        _UndoMove(
          index: index,
          previousValue: previousValue,
          previousNotes: previousNotes,
        ),
      );
    }

    _currentBoard[index] = digit;
    _pencilNotes[index].clear();

    if (isCorrect) {
      _removeDigitFromPeerNotes(index, digit);
      if (_isSolved()) {
        _finishWithVictory();
      } else {
        _persistActiveGame();
      }
    } else {
      _mistakes = _mistakes >= 3 ? 3 : _mistakes + 1;
      _triggerFlash(index, digit);
      if (_mistakes >= 3) {
        _status = GameStatus.lost;
        _isPaused = false;
        _stopTimer();
        unawaited(_storage.clearActiveGame());
      } else {
        _persistActiveGame();
      }
    }

    notifyListeners();
  }

  void _removeDigitFromPeerNotes(int index, int digit) {
    final row = index ~/ 9;
    final col = index % 9;
    for (var other = 0; other < 81; other++) {
      if (other == index) continue;
      final otherRow = other ~/ 9;
      final otherCol = other % 9;
      final sameBox =
          otherRow ~/ 3 == row ~/ 3 && otherCol ~/ 3 == col ~/ 3;
      if (otherRow == row || otherCol == col || sameBox) {
        _pencilNotes[other].remove(digit);
      }
    }
  }

  void _triggerFlash(int wrongIndex, int digit) {
    _flashTimer?.cancel();
    _flashingIndices.clear();

    final row = wrongIndex ~/ 9;
    final col = wrongIndex % 9;
    for (var other = 0; other < 81; other++) {
      if (other == wrongIndex) continue;
      if (_currentBoard[other] != digit) continue;
      final otherRow = other ~/ 9;
      final otherCol = other % 9;
      final sameBox =
          otherRow ~/ 3 == row ~/ 3 && otherCol ~/ 3 == col ~/ 3;
      if (otherRow == row || otherCol == col || sameBox) {
        _flashingIndices.add(other);
      }
    }

    if (_flashingIndices.isNotEmpty) {
      _flashTimer = Timer(const Duration(milliseconds: 280), () {
        _flashingIndices.clear();
        notifyListeners();
      });
    }
  }

  bool _isSolved() {
    for (var index = 0; index < 81; index++) {
      if (_currentBoard[index] != _solution[index]) return false;
    }
    return true;
  }

  void _finishWithVictory() {
    _status = GameStatus.won;
    _isPaused = false;
    _stopTimer();
    _newBestAchieved = _recordBestIfNeeded();
    unawaited(_storage.clearActiveGame());
  }

  bool _recordBestIfNeeded() {
    final current = _bestTimes[_difficulty];
    if (current == null || _elapsedSeconds < current) {
      _bestTimes[_difficulty] = _elapsedSeconds;
      unawaited(_storage.saveBestTimes(_bestTimes));
      return true;
    }
    return false;
  }

  void _startTimer() {
    _timer?.cancel();
    if (_status != GameStatus.playing || _isPaused) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_status != GameStatus.playing || _isPaused) return;
      _elapsedSeconds++;
      notifyListeners();
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _persistActiveGame() {
    if (_status == GameStatus.playing) {
      unawaited(_storage.saveActiveGame(_snapshot()));
    }
  }

  GameState _snapshot() {
    return GameState(
      difficulty: _difficulty,
      initialBoard: List<int>.from(_initialBoard),
      currentBoard: List<int>.from(_currentBoard),
      solution: List<int>.from(_solution),
      pencilNotes: [
        for (final notes in _pencilNotes) Set<int>.from(notes),
      ],
      mistakes: _mistakes,
      hintsRemaining: _hintsRemaining,
      elapsedSeconds: _elapsedSeconds,
      status: _status,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _flashTimer?.cancel();
    if (_status == GameStatus.playing) {
      unawaited(_storage.saveActiveGame(_snapshot()));
    }
    super.dispose();
  }
}
