import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../controllers/game_controller.dart';
import '../models/sudoku_cell.dart';
import '../theme/app_theme.dart';

class SudokuBoard extends StatelessWidget {
  const SudokuBoard({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    final currentBoard = controller.currentBoard;
    final initialBoard = controller.initialBoard;
    final solution = controller.solution;

    final cells = List<SudokuCell>.generate(81, (index) {
      final value = currentBoard[index];
      return SudokuCell(
        index: index,
        value: value,
        isGiven: initialBoard[index] != 0,
        isWrong: value != 0 && value != solution[index],
        notes: controller.notesAt(index),
      );
    });

    final selectedIndex = controller.selectedIndex;
    final matchingDigit =
        selectedIndex == null ? 0 : currentBoard[selectedIndex];
    final flashing = controller.flashingIndices;
    final selectedForBoard = selectedIndex;

    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth =
              constraints.hasBoundedWidth ? constraints.maxWidth : 320.0;
          final maxHeight =
              constraints.hasBoundedHeight ? constraints.maxHeight : maxWidth;
          final boardSize = math.min(maxWidth, maxHeight);
          final cellSize = boardSize / 9;

          final rows = <Widget>[];
          for (var row = 0; row < 9; row++) {
            final rowChildren = <Widget>[];
            for (var col = 0; col < 9; col++) {
              final index = row * 9 + col;
              final cell = cells[index];
              final isSelected = selectedForBoard == index;
              final isRowOrColumnHighlighted = selectedForBoard != null &&
                  cell.sharesRowOrColumnWith(selectedForBoard);
              final isMatchingDigit =
                  matchingDigit != 0 && cell.value == matchingDigit;
              final isFlashing = flashing.contains(index);

              rowChildren.add(
                Expanded(
                  child: _SudokuCellView(
                    cell: cell,
                    isSelected: isSelected,
                    isRowOrColumnHighlighted: isRowOrColumnHighlighted,
                    isMatchingDigit: isMatchingDigit,
                    isFlashing: isFlashing,
                    cellSize: cellSize,
                    palette: palette,
                    onTap: () => controller.selectCell(index),
                  ),
                ),
              );
            }
            rows.add(
		  Expanded(
		    child: Row(
		      crossAxisAlignment: CrossAxisAlignment.stretch,
		      children: rowChildren,
		    ),
		  ),
		);
          }

          return SizedBox(
            width: boardSize,
            height: boardSize,
            child: Stack(
              children: [
                Column(children: rows),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _SudokuGridPainter(
                        thinColor: palette.gridLine,
                        thickColor: palette.gridThick,
                        borderColor: palette.boardBorder,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SudokuCellView extends StatelessWidget {
  const _SudokuCellView({
    required this.cell,
    required this.isSelected,
    required this.isRowOrColumnHighlighted,
    required this.isMatchingDigit,
    required this.isFlashing,
    required this.cellSize,
    required this.palette,
    required this.onTap,
  });

  final SudokuCell cell;
  final bool isSelected;
  final bool isRowOrColumnHighlighted;
  final bool isMatchingDigit;
  final bool isFlashing;
  final double cellSize;
  final SudokuPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color background;
    if (isFlashing) {
      background = palette.flashBg;
    } else if (isSelected) {
      background = palette.selectedCellBg;
    } else if (cell.isWrong) {
      background = palette.mistakeBg;
    } else if (isMatchingDigit) {
      background = palette.matchingDigitBg;
    } else if (isRowOrColumnHighlighted) {
      background = palette.rowColHighlight;
    } else {
      background = palette.boardBackground;
    }

    Color foreground;
    if (isFlashing) {
      foreground = palette.flashText;
    } else if (cell.isWrong) {
      foreground = palette.mistakeText;
    } else if (isSelected) {
      foreground = palette.accent;
    } else if (isMatchingDigit) {
      foreground = palette.matchingDigitText;
    } else if (cell.isGiven) {
      foreground = palette.givenText;
    } else {
      foreground = palette.userText;
    }

    final noteColor = isSelected ? palette.accent : palette.noteText;
    final Widget content;

    if (cell.value != 0) {
      content = Padding(
        padding: EdgeInsets.all(cellSize * 0.12),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '${cell.value}',
            style: TextStyle(
              fontSize: cellSize * 0.56,
              fontWeight: cell.isGiven ? FontWeight.w700 : FontWeight.w600,
              height: 1,
              color: foreground,
            ),
          ),
        ),
      );
    } else if (cell.notes.isNotEmpty) {
      content = Padding(
        padding: EdgeInsets.all(cellSize * 0.04),
        child: Column(
          children: [
            for (var row = 0; row < 3; row++)
              Expanded(
                child: Row(
                  children: [
                    for (var col = 0; col < 3; col++)
                      Expanded(
                        child: Center(
                          child: cell.notes.contains(row * 3 + col + 1)
                              ? FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '${row * 3 + col + 1}',
                                    style: TextStyle(
                                      fontSize: cellSize * 0.20,
                                      fontWeight: FontWeight.w600,
                                      height: 1,
                                      color: noteColor,
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      );
    } else {
      content = const SizedBox.shrink();
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: isFlashing ? 80 : 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: background,
          border: isSelected
              ? Border.all(color: palette.accent, width: 2)
              : null,
        ),
        child: content,
      ),
    );
  }
}

class _SudokuGridPainter extends CustomPainter {
  const _SudokuGridPainter({
    required this.thinColor,
    required this.thickColor,
    required this.borderColor,
  });

  final Color thinColor;
  final Color thickColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.stroke;
    final width = size.width;
    final height = size.height;

    for (var index = 1; index < 9; index++) {
      final isThick = index % 3 == 0;
      paint.color = isThick ? thickColor : thinColor;
      paint.strokeWidth = isThick ? 2.2 : 0.8;
      paint.isAntiAlias = true;

      final x = width * index / 9;
      canvas.drawLine(Offset(x, 0), Offset(x, height), paint);

      final y = height * index / 9;
      canvas.drawLine(Offset(0, y), Offset(width, y), paint);
    }

    paint.color = borderColor;
    paint.strokeWidth = 2.4;
    final inset = paint.strokeWidth / 2;
    canvas.drawRect(
      Rect.fromLTWH(
        inset,
        inset,
        width - paint.strokeWidth,
        height - paint.strokeWidth,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _SudokuGridPainter oldDelegate) {
    return oldDelegate.thinColor != thinColor ||
        oldDelegate.thickColor != thickColor ||
        oldDelegate.borderColor != borderColor;
  }
}
