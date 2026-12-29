import 'package:flutter/material.dart';

import '../models/difficulty.dart';
import '../theme/app_theme.dart';
import '../utils/time_format.dart';

enum GameOverAction { restart, newGame }

enum VictoryAction { newGame }

class GameOverDialog extends StatelessWidget {
  const GameOverDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Game Over'),
      content: const Text('You reached 3 mistakes.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(GameOverAction.restart),
          child: const Text('Restart'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(GameOverAction.newGame),
          child: const Text('New Game'),
        ),
      ],
    );
  }
}

class VictoryDialog extends StatelessWidget {
  const VictoryDialog({
    super.key,
    required this.difficulty,
    required this.elapsedSeconds,
    required this.isNewBest,
    required this.bestSeconds,
  });

  final Difficulty difficulty;
  final int elapsedSeconds;
  final bool isNewBest;
  final int? bestSeconds;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Congratulations!'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('You solved the puzzle.'),
          const SizedBox(height: 16),
          _InfoRow(label: 'Difficulty', value: difficulty.label),
          const SizedBox(height: 8),
          _InfoRow(label: 'Time', value: formatSeconds(elapsedSeconds)),
          const SizedBox(height: 12),
          if (isNewBest)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: palette.accentSoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.emoji_events_outlined,
                    size: 18,
                    color: palette.accent,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'New best record!',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: palette.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else if (bestSeconds != null)
            Text(
              'Best: ${formatSeconds(bestSeconds!)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: palette.controlMuted,
              ),
            ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(VictoryAction.newGame),
          child: const Text('New Game'),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = SudokuPalette.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label: ',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: palette.controlMuted,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: palette.controlForeground,
          ),
        ),
      ],
    );
  }
}
