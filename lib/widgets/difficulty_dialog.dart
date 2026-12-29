import 'package:flutter/material.dart';

import '../models/difficulty.dart';

Future<Difficulty?> showDifficultyDialog(BuildContext context) {
  return showDialog<Difficulty>(
    context: context,
    builder: (context) => const DifficultyDialog(),
  );
}

class DifficultyDialog extends StatelessWidget {
  const DifficultyDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Select Difficulty'),
      contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      content: SizedBox(
        width: 260,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final difficulty in Difficulty.values) ...[
              SizedBox(
                width: double.infinity,
                height: 44,
                child: FilledButton.tonal(
                  onPressed: () => Navigator.of(context).pop(difficulty),
                  child: Text(
                    difficulty.label,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              if (difficulty != Difficulty.values.last)
                const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}
