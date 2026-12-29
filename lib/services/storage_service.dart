import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/difficulty.dart';
import '../models/game_state.dart';

class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String _activeGameKey = 'sudoku.active_game';
  static const String _bestTimesKey = 'sudoku.best_times';
  static const String _themeModeKey = 'sudoku.theme_mode';

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  GameState? loadActiveGame() {
    final raw = _prefs.getString(_activeGameKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return GameState.fromJson(decoded);
      }
      if (decoded is Map) {
        return GameState.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<void> saveActiveGame(GameState state) async {
    await _prefs.setString(_activeGameKey, jsonEncode(state.toJson()));
  }

  Future<void> clearActiveGame() async {
    await _prefs.remove(_activeGameKey);
  }

  Map<Difficulty, int> loadBestTimes() {
    final result = <Difficulty, int>{};
    final raw = _prefs.getString(_bestTimesKey);
    if (raw == null) return result;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        for (final difficulty in Difficulty.values) {
          final value = decoded[difficulty.name];
          if (value is int && value >= 0) {
            result[difficulty] = value;
          }
        }
      }
    } catch (_) {
      return result;
    }
    return result;
  }

  Future<void> saveBestTimes(Map<Difficulty, int> bestTimes) async {
    final encoded = <String, int>{
      for (final entry in bestTimes.entries) entry.key.name: entry.value,
    };
    await _prefs.setString(_bestTimesKey, jsonEncode(encoded));
  }

  ThemeMode loadThemeMode() {
    final raw = _prefs.getString(_themeModeKey);
    if (raw == 'dark') return ThemeMode.dark;
    return ThemeMode.light;
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    await _prefs.setString(
      _themeModeKey,
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }
}
