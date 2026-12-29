enum Difficulty { easy, medium, hard, expert, extreme }

extension DifficultyDetails on Difficulty {
  String get label {
    switch (this) {
      case Difficulty.easy:
        return 'Easy';
      case Difficulty.medium:
        return 'Medium';
      case Difficulty.hard:
        return 'Hard';
      case Difficulty.expert:
        return 'Expert';
      case Difficulty.extreme:
        return 'Extreme';
    }
  }

  int get minEmptyCells {
    switch (this) {
      case Difficulty.easy:
        return 36;
      case Difficulty.medium:
        return 42;
      case Difficulty.hard:
        return 48;
      case Difficulty.expert:
        return 52;
      case Difficulty.extreme:
        return 56;
    }
  }

  int get maxEmptyCells {
    switch (this) {
      case Difficulty.easy:
        return 40;
      case Difficulty.medium:
        return 46;
      case Difficulty.hard:
        return 51;
      case Difficulty.expert:
        return 55;
      case Difficulty.extreme:
        return 59;
    }
  }
}
