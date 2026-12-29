class SudokuCell {
  const SudokuCell({
    required this.index,
    required this.value,
    required this.isGiven,
    required this.isWrong,
    required this.notes,
  });

  final int index;
  final int value;
  final bool isGiven;
  final bool isWrong;
  final Set<int> notes;

  int get row => index ~/ 9;
  int get col => index % 9;

  bool sharesRowOrColumnWith(int otherIndex) {
    final otherRow = otherIndex ~/ 9;
    final otherCol = otherIndex % 9;
    return otherRow == row || otherCol == col;
  }
}
