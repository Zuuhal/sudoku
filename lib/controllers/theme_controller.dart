import 'dart:async';

import 'package:flutter/material.dart';

import '../services/storage_service.dart';

class ThemeController extends ChangeNotifier {
  ThemeController(this._storage) {
    _themeMode = _storage.loadThemeMode();
  }

  final StorageService _storage;
  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  bool get isDark => _themeMode == ThemeMode.dark;

  void toggle() {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    unawaited(_storage.saveThemeMode(_themeMode));
  }
}
