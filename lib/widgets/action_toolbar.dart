import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ActionToolbar extends StatelessWidget {
  const ActionToolbar({
    super.key,
    required this.onUndo,
    required this.onErase,
    required this.onTogglePencil,
    required this.onHint,
    required this.canUndo,
    required this.canErase,
    required this.pencilMode,
    required this.hintsRemaining,
    required this.enabled,
  });

  final VoidCallback onUndo;
  final VoidCallback onErase;
  final VoidCallback onTogglePencil;
  final VoidCallback onHint;
  final bool canUndo;
  final bool canErase;
  final bool pencilMode;
  final int hintsRemaining;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    return Row(
      children: [
        Expanded(
          child: _ToolbarButton(
            icon: Icons.undo_rounded,
            label: 'Undo',
            enabled: enabled && canUndo,
            onTap: onUndo,
            palette: palette,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _ToolbarButton(
            icon: Icons.backspace_outlined,
            label: 'Erase',
            enabled: enabled && canErase,
            onTap: onErase,
            palette: palette,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _ToolbarButton(
            icon: Icons.edit_outlined,
            label: 'Pencil',
            badge: pencilMode ? 'ON' : 'OFF',
            badgeFilled: pencilMode,
            highlight: pencilMode,
            enabled: enabled,
            onTap: onTogglePencil,
            palette: palette,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _ToolbarButton(
            icon: Icons.lightbulb_outline_rounded,
            label: 'Hint',
            badge: '$hintsRemaining',
            badgeFilled: hintsRemaining > 0,
            enabled: enabled && hintsRemaining > 0,
            onTap: onHint,
            palette: palette,
          ),
        ),
      ],
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  const _ToolbarButton({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
    required this.palette,
    this.badge,
    this.badgeFilled = false,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final String? badge;
  final bool badgeFilled;
  final bool highlight;
  final bool enabled;
  final VoidCallback onTap;
  final SudokuPalette palette;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = !enabled
        ? palette.controlBackground
        : (highlight ? palette.accentSoft : palette.controlBackground);
    final foregroundColor = !enabled
        ? palette.controlMuted
        : (highlight ? palette.accent : palette.controlForeground);

    return Opacity(
      opacity: enabled ? 1.0 : 0.45,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 54,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: foregroundColor),
                const SizedBox(height: 2),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: foregroundColor,
                          ),
                        ),
                        if (badge != null) ...[
                          const SizedBox(width: 3),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: badgeFilled ? palette.accent : null,
                              border: badgeFilled
                                  ? null
                                  : Border.all(
                                      color: foregroundColor,
                                      width: 1,
                                    ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              badge!,
                              style: TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                                color: badgeFilled
                                    ? Colors.white
                                    : foregroundColor,
                              ),
                            ),
                          ),
                        ],
                      ],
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
