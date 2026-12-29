import 'dart:async';

import 'package:flutter/material.dart';

import '../controllers/game_controller.dart';
import '../controllers/theme_controller.dart';
import '../models/difficulty.dart';
import '../models/game_state.dart';
import '../services/sudoku_generator.dart';
import '../theme/app_theme.dart';
import '../utils/time_format.dart';
import '../widgets/action_toolbar.dart';
import '../widgets/difficulty_dialog.dart';
import '../widgets/game_over_dialog.dart';
import '../widgets/loading_overlay.dart';
import '../widgets/number_pad.dart';
import '../widgets/sudoku_board.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.controller,
    required this.themeController,
  });

  final GameController controller;
  final ThemeController themeController;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  bool _isGenerating = false;
  bool _dialogOpen = false;
  bool _isExiting = false;

  GameController get _controller => widget.controller;

  ThemeController get _themeController => widget.themeController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller.enterScreen();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _controller.pauseGame();
    }
  }

  Future<void> _handleBack() async {
    if (_isExiting) return;
    _isExiting = true;
    await _controller.pauseAndSaveForExit();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _handleDigitTap(int digit) async {
    if (!_controller.isActive || _dialogOpen) return;
    _controller.inputDigit(digit);
    await _maybeShowEndDialog();
  }

  Future<void> _handleHint() async {
    if (!_controller.isActive || _dialogOpen) return;
    final outcome = _controller.useHint();
    if (outcome == HintOutcome.noEmptyCellSelected) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Please select an empty cell first.'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      return;
    }
    if (outcome == HintOutcome.used) {
      await _maybeShowEndDialog();
    }
  }

  Future<void> _maybeShowEndDialog() async {
    if (_dialogOpen || !mounted) return;

    if (_controller.status == GameStatus.lost) {
      _dialogOpen = true;
      final action = await showDialog<GameOverAction>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const GameOverDialog(),
      );
      _dialogOpen = false;
      if (!mounted) return;
      if (action == GameOverAction.restart) {
        _controller.restartCurrentPuzzle();
      } else if (action == GameOverAction.newGame) {
        await _openNewGameFlow();
      }
    } else if (_controller.status == GameStatus.won) {
      _dialogOpen = true;
      final action = await showDialog<VictoryAction>(
        context: context,
        barrierDismissible: false,
        builder: (_) => VictoryDialog(
          difficulty: _controller.difficulty,
          elapsedSeconds: _controller.elapsedSeconds,
          isNewBest: _controller.newBestAchieved,
          bestSeconds: _controller.bestSeconds,
        ),
      );
      _dialogOpen = false;
      if (!mounted) return;
      if (action == VictoryAction.newGame) {
        await _openNewGameFlow();
      }
    }
  }

  Future<void> _openNewGameFlow() async {
    final difficulty = await showDifficultyDialog(context);
    if (difficulty == null || !mounted) return;

    setState(() => _isGenerating = true);
    GeneratedPuzzle? puzzle;
    try {
      puzzle = await generatePuzzleAsync(difficulty);
    } catch (_) {
      puzzle = null;
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }

    if (!mounted) return;
    if (puzzle == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not generate a puzzle. Please try again.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    _controller.startNewGame(difficulty, puzzle);
    _controller.enterScreen();
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = Theme.of(context).scaffoldBackgroundColor;
    return AppBar(
      backgroundColor: background,
      foregroundColor: Theme.of(context).colorScheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        tooltip: 'Back',
        onPressed: () => unawaited(_handleBack()),
      ),
      actions: [
        IconButton(
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
          tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
          onPressed: _themeController.toggle,
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    final active = _controller.isActive;
    final remainingCounts = <int>[
      for (var digit = 1; digit <= 9; digit++)
        _controller.remainingCount(digit),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Column(
        children: [
          _StatusHeader(controller: _controller),
          const SizedBox(height: 8),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 520,
                  maxHeight: 520,
                ),
                child: Stack(
                  children: [
                    SudokuBoard(controller: _controller),
                    if (_controller.isPaused)
                      Positioned.fill(
                        child: _PausedOverlay(
                          onResume: _controller.resumeGame,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          ActionToolbar(
            onUndo: _controller.undo,
            onErase: _controller.eraseSelected,
            onTogglePencil: _controller.togglePencilMode,
            onHint: () => unawaited(_handleHint()),
            canUndo: _controller.canUndo,
            canErase: _controller.canErase,
            pencilMode: _controller.isPencilMode,
            hintsRemaining: _controller.hintsRemaining,
            enabled: active,
          ),
          const SizedBox(height: 10),
          NumberPad(
            remainingCounts: remainingCounts,
            enabled: active,
            onDigitTap: (digit) => unawaited(_handleDigitTap(digit)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        unawaited(_handleBack());
      },
      child: Stack(
        children: [
          Scaffold(
            appBar: _buildAppBar(context),
            body: SafeArea(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => _buildContent(context),
              ),
            ),
          ),
          if (_isGenerating)
            const Positioned.fill(child: LoadingOverlay()),
        ],
      ),
    );
  }
}

class _StatusHeader extends StatelessWidget {
  const _StatusHeader({required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    final best = controller.bestSeconds;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: Align(
            alignment: Alignment.topLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'Mistakes: ${controller.mistakes}/3',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: controller.mistakes > 0
                      ? palette.mistakeText
                      : palette.controlForeground,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          flex: 4,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  best == null
                      ? 'Best: --:--'
                      : 'Best: ${formatSeconds(best)}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: palette.accent,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  controller.difficulty.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: palette.controlMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 4,
          child: Align(
            alignment: Alignment.topRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formatSeconds(controller.elapsedSeconds),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: palette.controlForeground,
                    ),
                  ),
                  const SizedBox(width: 2),
                  IconButton(
                    onPressed: controller.status == GameStatus.playing
                        ? controller.togglePause
                        : null,
                    icon: Icon(
                      controller.isPaused
                          ? Icons.play_arrow_rounded
                          : Icons.pause_rounded,
                    ),
                    iconSize: 22,
                    tooltip: controller.isPaused ? 'Resume' : 'Pause',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 34,
                      height: 34,
                    ),
                    color: palette.accent,
                    disabledColor: palette.controlMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PausedOverlay extends StatelessWidget {
  const _PausedOverlay({required this.onResume});

  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        color: palette.boardBackground,
        border: Border.all(color: palette.boardBorder, width: 2.4),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.pause_circle_outline_rounded,
              size: 44,
              color: palette.accent,
            ),
            const SizedBox(height: 8),
            Text(
              'Paused',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: palette.controlForeground,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onResume,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Resume'),
            ),
          ],
        ),
      ),
    );
  }
}
