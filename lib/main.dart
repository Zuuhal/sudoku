import 'package:flutter/material.dart';

import 'controllers/theme_controller.dart';
import 'screens/home_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.create();
  final themeController = ThemeController(storage);
  runApp(SudokuApp(storage: storage, themeController: themeController));
}

class SudokuApp extends StatelessWidget {
  const SudokuApp({
    super.key,
    required this.storage,
    required this.themeController,
  });

  final StorageService storage;
  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        return MaterialApp(
          title: 'Sudoku',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeController.themeMode,
          home: HomeScreen(
            storage: storage,
            themeController: themeController,
          ),
        );
      },
    );
  }
}
