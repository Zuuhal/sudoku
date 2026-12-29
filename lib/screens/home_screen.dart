import 'package:flutter/material.dart';

import '../controllers/game_controller.dart';
import '../controllers/theme_controller.dart';
import '../models/game_state.dart';
import '../services/storage_service.dart';
import '../services/sudoku_generator.dart';
import '../widgets/difficulty_dialog.dart';
import '../widgets/loading_overlay.dart';
import 'game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.storage,
    required this.themeController,
  });

  final StorageService storage;
  final ThemeController themeController;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _hasSavedGame = false;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _hasSavedGame = _readHasSavedGame();
  }

  bool _readHasSavedGame() {
    final state = widget.storage.loadActiveGame();
    return state != null && state.status == GameStatus.playing;
  }

  void _refreshSavedGame() {
    final hasSavedGame = _readHasSavedGame();
    if (mounted && hasSavedGame != _hasSavedGame) {
      setState(() => _hasSavedGame = hasSavedGame);
    }
  }

  Future<void> _onContinuePressed() async {
    if (_isGenerating) return;
    final state = widget.storage.loadActiveGame();
    if (state == null || state.status != GameStatus.playing) {
      _refreshSavedGame();
      return;
    }

    final controller = GameController(storage: widget.storage);
    controller.restore(state);

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          controller: controller,
          themeController: widget.themeController,
        ),
      ),
    );

    if (mounted) {
      _refreshSavedGame();
    }
  }

  Future<void> _onNewGamePressed() async {
    if (_isGenerating) return;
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

    final controller = GameController(storage: widget.storage);
    controller.startNewGame(difficulty, puzzle);

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          controller: controller,
          themeController: widget.themeController,
        ),
      ),
    );

    if (mounted) {
      _refreshSavedGame();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      children: [
        Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 24,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Sudoku',
                        style: TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 48),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: FilledButton(
                          onPressed: _hasSavedGame && !_isGenerating
                              ? _onContinuePressed
                              : null,
                          style: FilledButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          child: const Text('Continue'),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: OutlinedButton(
                          onPressed:
                              _isGenerating ? null : _onNewGamePressed,
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          child: const Text('New Game'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_isGenerating)
          const Positioned.fill(child: LoadingOverlay()),
      ],
    );
  }
}
