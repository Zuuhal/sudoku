import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final seed = isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB);
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );
    final background =
        isDark ? const Color(0xFF121417) : const Color(0xFFF8FAFC);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
    );
  }
}

class SudokuPalette {
  const SudokuPalette({
    required this.boardBackground,
    required this.givenText,
    required this.userText,
    required this.noteText,
    required this.selectedCellBg,
    required this.rowColHighlight,
    required this.matchingDigitBg,
    required this.matchingDigitText,
    required this.mistakeText,
    required this.mistakeBg,
    required this.flashBg,
    required this.flashText,
    required this.gridLine,
    required this.gridThick,
    required this.boardBorder,
    required this.accent,
    required this.accentSoft,
    required this.controlBackground,
    required this.controlForeground,
    required this.controlMuted,
  });

  final Color boardBackground;
  final Color givenText;
  final Color userText;
  final Color noteText;
  final Color selectedCellBg;
  final Color rowColHighlight;
  final Color matchingDigitBg;
  final Color matchingDigitText;
  final Color mistakeText;
  final Color mistakeBg;
  final Color flashBg;
  final Color flashText;
  final Color gridLine;
  final Color gridThick;
  final Color boardBorder;
  final Color accent;
  final Color accentSoft;
  final Color controlBackground;
  final Color controlForeground;
  final Color controlMuted;

  static SudokuPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  static const light = SudokuPalette(
    boardBackground: Color(0xFFFFFFFF),
    givenText: Color(0xFF1E293B),
    userText: Color(0xFF2563EB),
    noteText: Color(0xFF64748B),
    selectedCellBg: Color(0xFFBFDBFE),
    rowColHighlight: Color(0xFFEEF2F7),
    matchingDigitBg: Color(0xFFDBEAFE),
    matchingDigitText: Color(0xFF1D4ED8),
    mistakeText: Color(0xFFDC2626),
    mistakeBg: Color(0xFFFEE2E2),
    flashBg: Color(0xFF334155),
    flashText: Color(0xFFFFFFFF),
    gridLine: Color(0xFFCBD5E1),
    gridThick: Color(0xFF334155),
    boardBorder: Color(0xFF1E293B),
    accent: Color(0xFF2563EB),
    accentSoft: Color(0xFFDBEAFE),
    controlBackground: Color(0xFFEEF2F7),
    controlForeground: Color(0xFF1E293B),
    controlMuted: Color(0xFF64748B),
  );

  static const dark = SudokuPalette(
    boardBackground: Color(0xFF1B1E24),
    givenText: Color(0xFFF1F5F9),
    userText: Color(0xFF60A5FA),
    noteText: Color(0xFF94A3B8),
    selectedCellBg: Color(0xFF2B4C7E),
    rowColHighlight: Color(0xFF232831),
    matchingDigitBg: Color(0xFF1C3557),
    matchingDigitText: Color(0xFF93C5FD),
    mistakeText: Color(0xFFF87171),
    mistakeBg: Color(0xFF3B1F1F),
    flashBg: Color(0xFF64748B),
    flashText: Color(0xFFFFFFFF),
    gridLine: Color(0xFF3A404B),
    gridThick: Color(0xFF94A3B8),
    boardBorder: Color(0xFFCBD5E1),
    accent: Color(0xFF60A5FA),
    accentSoft: Color(0xFF1E3A5F),
    controlBackground: Color(0xFF232831),
    controlForeground: Color(0xFFF1F5F9),
    controlMuted: Color(0xFF94A3B8),
  );
}
