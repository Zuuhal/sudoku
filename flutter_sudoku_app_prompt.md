# Flutter Sudoku App Specification & Implementation Prompt

Build a clean, offline-first **Flutter Sudoku** application in **English** with persistent local storage, a minimal classic UI, and full **Light / Dark** theme support. Keep the architecture simple, modular, and maintainable.

---

## 1. Tech Stack & Architecture
- **Framework:** Flutter (latest stable, Material 3)
- **State Management:** `ChangeNotifier` (e.g. `GameController`, `ThemeController`) with `ListenableBuilder` / `AnimatedBuilder` (no heavy third-party state libraries needed).
- **Local Persistence:** `shared_preferences` (store unfinished game state, best times per difficulty, and selected theme mode).
- **Suggested Folder Structure:**
  ```text
  lib/
  ├── main.dart
  ├── models/
  │   ├── difficulty.dart
  │   ├── sudoku_cell.dart
  │   └── game_state.dart
  ├── services/
  │   ├── sudoku_generator.dart
  │   └── storage_service.dart
  ├── controllers/
  │   ├── game_controller.dart
  │   └── theme_controller.dart
  ├── screens/
  │   ├── home_screen.dart
  │   └── game_screen.dart
  └── widgets/
      ├── difficulty_dialog.dart
      ├── sudoku_board.dart
      ├── action_toolbar.dart
      ├── number_pad.dart
      └── game_over_dialog.dart
  ```

---

## 2. Visual Design & Theme
- **Languages:** All UI text must be in **English**.
- **Themes:** Provide **Light** and **Dark** themes only.
  - **Light Theme:** White/off-white background, dark slate text for fixed numbers, crisp blue accent for selected/matching numbers and highlights, subtle gray tint for active row/column, soft blue background for matching digits, red text/tint for mistakes, clear thin cell borders and thicker 3×3 box borders.
  - **Dark Theme:** Dark charcoal background with high-contrast readable text, muted dark slate row/column highlight, distinct blue accent for selected/matching numbers, clear red for mistakes, and well-contrasted 3×3 borders.
- **No Ads / No Clutter:** Do not include any ad banners, coin counters, help (`?`) icon, overflow (`...`) menu, or lightning (`⚡`) quick-input toggle.

---

## 3. Home Screen (`home_screen.dart`)
- Simple, centered layout with the app title (**Sudoku**) and two main buttons:
  1. **`Continue`**
     - Enabled **only** if an unfinished, non-lost, non-completed game is saved locally.
     - Disabled (visually dimmed and non-clickable) if there is no unfinished game.
     - Tapping opens the Game Screen and resumes the saved game state and timer.
  2. **`New Game`**
     - Opens a compact modal dialog (`difficulty_dialog.dart`) displaying 5 difficulty options:
       - `Easy`
       - `Medium`
       - `Hard`
       - `Expert`
       - `Extreme`
     - Selecting any difficulty generates a new offline puzzle and opens the Game Screen.
- **No theme toggle button** is needed on the Home Screen (theme toggle lives only in the Game Screen top bar).

---

## 4. Game Screen Layout (`game_screen.dart`)

### 4.1 Top App Bar
- **Left:** Back arrow (`←`)
  - Immediately pauses/freezes the timer, saves the current game state locally, and returns to the Home Screen.
  - The user can resume later using `Continue`.
- **Right:** Theme icon button (single tap toggles **Light ↔ Dark** immediately and persists the preference).
- **Removed:** No coin counter, no `?` icon, no `...` menu.

### 4.2 Status Header (Directly Above the Board)
- **Center (top line, accent blue):** `Best: MM:SS` (shows the shortest completed time for the current difficulty, or `Best: --:--` if no record exists yet).
- **Center (second line):** Current difficulty label (`Easy`, `Medium`, `Hard`, `Expert`, or `Extreme`).
- **Top Left:** `Mistakes: X/3`
- **Top Right:** Elapsed timer `MM:SS` + Pause/Play icon button (`II` / `▶`).
  - When paused, the timer stops and the board contents are hidden/masked (e.g., blurred or covered with a clean `Paused` overlay with a `Resume` button) so the player cannot solve while paused.

### 4.3 9×9 Sudoku Board (`sudoku_board.dart`)
- Square 9×9 grid with thin inner grid lines and thicker 3×3 subgrid borders.
- **Selection & Highlighting Rules:**
  - Tapping a cell selects it.
  - **Only the selected cell's row and column** receive a subtle darkened/shaded highlight (do **not** shade the 3×3 box unless it is part of the same row/column).
  - If the selected cell contains a digit (or right after the player fills an empty cell with a digit), **all cells containing that same digit** highlight in blue (blue cell background with matching accent styling).
- **Mistake Visual Feedback:**
  - If the player enters a wrong digit into an empty cell:
    - The wrong digit stays in the cell in **red**.
    - `Mistakes` increments by `1` (max `3`).
    - Any conflicting digit(s) causing the conflict (e.g., the same digit in the same row, column, or 3×3 box) **briefly flash dark and return to normal** (short pulse animation, ~300–500ms).
- **Cell Number Locking:**
  - Given (initial puzzle) numbers cannot be edited or erased.
  - **Correctly placed user numbers are locked** and cannot be erased or overwritten.
  - Only **wrong** user entries and **pencil notes** can be erased/replaced.

### 4.4 Action Toolbar (`action_toolbar.dart`)
Four evenly spaced buttons directly below the board:
1. **`Undo`**
   - Reverts the last player action (entering a wrong digit, erasing, toggling pencil notes).
   - **Important:** Undoing a wrong move **does NOT decrement the `Mistakes` count**.
2. **`Erase`**
   - Clears wrong numbers or pencil notes in the selected cell.
   - Does nothing on initial given cells or correctly placed numbers.
3. **`Pencil`** (shows `ON` / `OFF` badge)
   - When `ON`, tapping a number (`1–9`) toggles a small candidate note in the selected empty cell at its exact 3×3 mini-grid position:
     - `1` → top-left, `2` → top-center, `3` → top-right
     - `4` → middle-left, `5` → center, `6` → middle-right
     - `7` → bottom-left, `8` → bottom-center, `9` → bottom-right
   - Turning `Pencil` `OFF` **keeps** all existing pencil notes visible.
   - **Auto-removal:** Whenever a **correct** digit `d` is placed in a cell:
     - Clear all pencil notes inside that cell.
     - Automatically remove digit `d` from the pencil notes of all other cells in the **same row, same column, and same 3×3 box**.
4. **`Hint`** (shows remaining badge: `1` or `0`)
   - Limited to **1 use per game**.
   - If no empty cell is selected when tapped, show a brief floating toast/snackbar: `"Please select an empty cell first."` (do not consume the hint).
   - If an empty cell is selected and `hintsRemaining > 0`, fill it with the correct solution digit, clear its notes, trigger pencil auto-removal, highlight matching digits in blue, and decrement `hintsRemaining` to `0` (disabling the button).

### 4.5 Number Pad (`number_pad.dart`)
- Single horizontal row of 9 buttons (`1` through `9`) styled as clean rounded vertical cards.
- Beneath each digit, display the **remaining count** of that digit needed to finish the puzzle (e.g., `9 - countOfCorrectlyPlacedDigit`).
- When all 9 occurrences of a digit are correctly placed (remaining count reaches `0`), **disable** and visually dim that button.
- Tapping a digit when an empty cell is selected:
  - In **Pencil mode:** toggles that candidate note in the cell.
  - In **Normal mode:** places the digit.
    - If correct: locks the digit, highlights all matching digits in blue, clears/updates pencil notes, updates remaining count, and checks for victory.
    - If wrong: displays the digit in red, increments `Mistakes`, triggers the brief dark flash on the conflicting cell(s), and checks for Game Over (`3/3`).

---

## 5. End-of-Game Flows

### 5.1 Game Over (3/3 Mistakes)
- Stop the timer and remove the saved `Continue` game state.
- Display a modal dialog (`game_over_dialog.dart`) titled `"Game Over"` with message `"You reached 3 mistakes."` and two buttons:
  1. **`Restart`** — Resets the **exact same puzzle** (same initial clues, `00:00` timer, `0/3` mistakes, `1` hint, empty notes/undo stack) and starts immediately.
  2. **`New Game`** — Opens the exact same difficulty selection dialog (`Easy`, `Medium`, `Hard`, `Expert`, `Extreme`) used on the Home Screen.

### 5.2 Victory (All 81 Cells Correctly Filled)
- Stop the timer and clear the saved `Continue` game state.
- Compare elapsed time with `Best` for the current difficulty; if it is lower (or no record exists), update and persist the new best time.
- Show a clean congratulations dialog displaying the difficulty, completion time, whether it is a new best record, and a **`New Game`** button (opening the difficulty dialog).

---

## 6. Offline Sudoku Generator (`sudoku_generator.dart`)
- Implement a pure-Dart backtracking Sudoku generator & solver:
  1. Generate a valid completed 9×9 board (using randomized candidate ordering so every game is unique).
  2. Remove cells according to difficulty while ensuring the puzzle remains solvable with a **unique solution**:
     - `Easy`: ~36–40 empty cells
     - `Medium`: ~42–46 empty cells
     - `Hard`: ~48–51 empty cells
     - `Expert`: ~52–55 empty cells
     - `Extreme`: ~56–59 empty cells
  3. Return both `puzzle` (initial board) and `solution` (completed 9×9 grid).

---

## 7. Persistence (`storage_service.dart`)
Persist the following using `shared_preferences` (JSON encoded):
- **Active Game State:** `difficulty`, `initialBoard`, `currentBoard`, `solution`, `pencilNotes`, `mistakes`, `hintsRemaining`, `elapsedSeconds`, `status` (clear on victory or game over).
- **Best Times:** Map of `Difficulty -> bestSeconds` (only updated when a game is won).
- **Theme Mode:** `'light'` or `'dark'`.

---

## 8. Deliverables & Quality Checklist
1. Provide complete, runnable Flutter code with no placeholders or `TODO`s.
2. Add `shared_preferences` to `pubspec.yaml` and run cleanly on Android/iOS without errors.
3. Ensure timer ticks properly (only while on the Game Screen and not paused/finished) and handles app lifecycle / back navigation cleanly.
4. Keep UI responsive on different mobile screen sizes (no RenderFlex overflow on the board or number pad).