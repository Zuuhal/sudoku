import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/difficulty.dart';

class GeneratedPuzzle {
  const GeneratedPuzzle({required this.puzzle, required this.solution});

  final List<int> puzzle;
  final List<int> solution;
}

Future<GeneratedPuzzle> generatePuzzleAsync(Difficulty difficulty) async {
  final result = await compute(_generatePuzzleInIsolate, difficulty.index);
  final puzzle = result['puzzle'];
  final solution = result['solution'];
  if (puzzle == null || solution == null) {
    throw StateError('Puzzle generation failed.');
  }
  return GeneratedPuzzle(
    puzzle: List<int>.from(puzzle),
    solution: List<int>.from(solution),
  );
}

Map<String, List<int>> _generatePuzzleInIsolate(int difficultyIndex) {
  final generated = SudokuGenerator.generate(
    Difficulty.values[difficultyIndex],
  );
  return <String, List<int>>{
    'puzzle': generated.puzzle,
    'solution': generated.solution,
  };
}

class SudokuGenerator {
  SudokuGenerator._();

  static GeneratedPuzzle generate(Difficulty difficulty, {Random? random}) {
    final rng = random ?? Random();
    final minEmpty = difficulty.minEmptyCells;
    final maxEmpty = difficulty.maxEmptyCells;

    GeneratedPuzzle? bestAttempt;
    var bestRemoved = -1;

    for (var attempt = 0; attempt < 30; attempt++) {
      final solution = _generateCompleteBoard(rng);
      final puzzle = List<int>.from(solution);
      final order = List<int>.generate(81, (index) => index)..shuffle(rng);
      final target = minEmpty + rng.nextInt(maxEmpty - minEmpty + 1);
      var removed = 0;

      for (final index in order) {
        if (removed >= target) break;
        final backup = puzzle[index];
        puzzle[index] = 0;
        if (_countSolutions(puzzle, limit: 2) == 1) {
          removed++;
        } else {
          puzzle[index] = backup;
        }
      }

      if (removed > bestRemoved) {
        bestRemoved = removed;
        bestAttempt = GeneratedPuzzle(
          puzzle: List<int>.from(puzzle),
          solution: List<int>.from(solution),
        );
      }

      if (removed >= minEmpty) {
        return GeneratedPuzzle(puzzle: puzzle, solution: solution);
      }
    }

    return bestAttempt!;
  }

  static List<int> _generateCompleteBoard(Random rng) {
    final board = List<int>.filled(81, 0);
    final rowMask = List<int>.filled(9, 0);
    final colMask = List<int>.filled(9, 0);
    final boxMask = List<int>.filled(9, 0);

    bool fill(int index) {
      if (index == 81) return true;

      final row = index ~/ 9;
      final col = index % 9;
      final box = (row ~/ 3) * 3 + col ~/ 3;
      final used = rowMask[row] | colMask[col] | boxMask[box];

      final candidates = <int>[];
      for (var digit = 1; digit <= 9; digit++) {
        final bit = 1 << (digit - 1);
        if ((used & bit) == 0) {
          candidates.add(digit);
        }
      }

      for (var i = candidates.length - 1; i > 0; i--) {
        final j = rng.nextInt(i + 1);
        final temp = candidates[i];
        candidates[i] = candidates[j];
        candidates[j] = temp;
      }

      for (final digit in candidates) {
        final bit = 1 << (digit - 1);
        board[index] = digit;
        rowMask[row] |= bit;
        colMask[col] |= bit;
        boxMask[box] |= bit;

        if (fill(index + 1)) return true;

        board[index] = 0;
        rowMask[row] ^= bit;
        colMask[col] ^= bit;
        boxMask[box] ^= bit;
      }

      return false;
    }

    fill(0);
    return board;
  }

  static int _countSolutions(List<int> source, {int limit = 2}) {
    final board = List<int>.from(source);
    final rowMask = List<int>.filled(9, 0);
    final colMask = List<int>.filled(9, 0);
    final boxMask = List<int>.filled(9, 0);

    for (var index = 0; index < 81; index++) {
      final value = board[index];
      if (value == 0) continue;
      final row = index ~/ 9;
      final col = index % 9;
      final box = (row ~/ 3) * 3 + col ~/ 3;
      final bit = 1 << (value - 1);
      rowMask[row] |= bit;
      colMask[col] |= bit;
      boxMask[box] |= bit;
    }

    var solutions = 0;

    void search() {
      if (solutions >= limit) return;

      var bestIndex = -1;
      var bestMask = 0;
      var bestCount = 10;

      for (var index = 0; index < 81; index++) {
        if (board[index] != 0) continue;
        final row = index ~/ 9;
        final col = index % 9;
        final box = (row ~/ 3) * 3 + col ~/ 3;
        final mask = (~(rowMask[row] | colMask[col] | boxMask[box])) & 0x1FF;
        final count = _popCount(mask);
        if (count == 0) return;
        if (count < bestCount) {
          bestCount = count;
          bestIndex = index;
          bestMask = mask;
          if (count == 1) break;
        }
      }

      if (bestIndex == -1) {
        solutions++;
        return;
      }

      final row = bestIndex ~/ 9;
      final col = bestIndex % 9;
      final box = (row ~/ 3) * 3 + col ~/ 3;
      var mask = bestMask;

      while (mask != 0 && solutions < limit) {
        final bit = mask & -mask;
        mask ^= bit;
        final digit = bit.bitLength;

        board[bestIndex] = digit;
        rowMask[row] |= bit;
        colMask[col] |= bit;
        boxMask[box] |= bit;

        search();

        rowMask[row] ^= bit;
        colMask[col] ^= bit;
        boxMask[box] ^= bit;
        board[bestIndex] = 0;
      }
    }

    search();
    return solutions;
  }

  static int _popCount(int value) {
    var count = 0;
    var current = value;
    while (current != 0) {
      current &= current - 1;
      count++;
    }
    return count;
  }
}
