import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class NumberPad extends StatelessWidget {
  const NumberPad({
    super.key,
    required this.remainingCounts,
    required this.enabled,
    required this.onDigitTap,
  });

  final List<int> remainingCounts;
  final bool enabled;
  final ValueChanged<int> onDigitTap;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    return Row(
      children: [
        for (var index = 0; index < 9; index++) ...[
          if (index > 0) const SizedBox(width: 3),
          Expanded(
            child: _NumberButton(
              digit: index + 1,
              remaining: index < remainingCounts.length
                  ? remainingCounts[index]
                  : 0,
              enabled: enabled &&
                  index < remainingCounts.length &&
                  remainingCounts[index] > 0,
              onTap: () => onDigitTap(index + 1),
              palette: palette,
            ),
          ),
        ],
      ],
    );
  }
}

class _NumberButton extends StatelessWidget {
  const _NumberButton({
    required this.digit,
    required this.remaining,
    required this.enabled,
    required this.onTap,
    required this.palette,
  });

  final int digit;
  final int remaining;
  final bool enabled;
  final VoidCallback onTap;
  final SudokuPalette palette;

  @override
  Widget build(BuildContext context) {
    final digitColor = enabled ? palette.accent : palette.controlMuted;
    return Opacity(
      opacity: enabled ? 1.0 : 0.35,
      child: Material(
        color: palette.controlBackground,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            height: 60,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$digit',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      height: 1,
                      color: digitColor,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$remaining',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      height: 1,
                      color: palette.controlMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
