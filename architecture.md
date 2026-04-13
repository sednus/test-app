# Modular Directory Map: WordHive App

Based on the technical specifications and the need for a clean separation of concerns, the following modular directory map outlines the recommended structure for the WordHive Flutter application. This architecture ensures maintainability, scalability, and ease of collaboration.

```text
word_hive/
├── assets/
│   └── data/
│       └── dictionary.json         # (Future scope/Asset) The raw JSON dictionary file containing valid words and pangrams.
├── lib/
│   ├── models/
│   │   └── puzzle.dart             # Data model representing the core Puzzle configuration and JSON serialization/deserialization.
│   ├── services/
│   │   ├── dictionary_service.dart # Handles data fetching and parsing of the dictionary JSON (mocked initially).
│   │   └── puzzle_generator.dart   # Encapsulates the core Pangram-First generation algorithm and valid word filtering.
│   ├── state/
│   │   └── game_state.dart         # The Provider (ChangeNotifier) managing app state, scoring, hints, and SharedPreferences persistence.
│   ├── screens/
│   │   └── game_screen.dart        # The main scaffold, AppBar, layout structure, and ScaffoldMessenger feedback UI.
│   ├── widgets/
│   │   └── hexagon_grid.dart       # Reusable UI components: HexagonGrid (LayoutBuilder), HexagonWidget, and FlatTopHexagonClipper.
│   └── main.dart                   # Application entry point, theme configuration, and Provider scope initialization.
├── pubspec.yaml                    # Project metadata and dependencies (flutter, provider, shared_preferences).
└── README.md                       # Developer documentation, setup instructions, and architecture overview.
```

---

## Detailed File Responsibilities

### 1. `lib/main.dart`
*   **Purpose:** The bootstrap file for the Flutter application.
*   **Contents:** 
    *   `main()` function.
    *   Initialization of `ChangeNotifierProvider` for `GameState`.
    *   `WordHiveApp` widget containing the `MaterialApp` configuration, custom minimalist theme (Golden Yellow/Light Grey), and routing (pointing to `GameScreen`).

### 2. `lib/models/puzzle.dart`
*   **Purpose:** To define the blueprint for a game session's data.
*   **Contents:**
    *   `Puzzle` class.
    *   Properties: `centerLetter`, `outerLetters`, `validWords`, `pangram`.
    *   Methods: `toJson()`, `fromJson()` for seamless integration with `shared_preferences`.

### 3. `lib/services/dictionary_service.dart`
*   **Purpose:** To manage external or local dictionary data fetching.
*   **Contents:**
    *   `DictionaryService` class.
    *   Methods: `fetchDictionary()` (Currently returning the mocked JSON string with 50-100 sample words, designed to easily swap to `rootBundle.loadString` for actual assets).

### 4. `lib/services/puzzle_generator.dart`
*   **Purpose:** To isolate the heavy business logic of puzzle creation.
*   **Contents:**
    *   `PuzzleGenerator` class.
    *   Methods: `generatePuzzle()`. It injects `DictionaryService`, runs the pangram-first algorithm, filters valid words (>= 4 letters, includes center letter, limited to the 7 unique characters), and enforces the `>35` valid words rule.

### 5. `lib/state/game_state.dart`
*   **Purpose:** To act as the central brain of the user session, managing reactivity.
*   **Contents:**
    *   `GameState` class extending `ChangeNotifier`.
    *   Variables: `currentPuzzle`, `foundWords`, `currentInput`, `score`, `isLoading`, `hintsRemaining`.
    *   Methods: `_initGame()`, `generateNewPuzzle()`, `appendInput()`, `deleteLast()`, `shuffleOuterLetters()`, `submitWord()`, `useHint()`, `_saveState()`, `_recalculateScore()`.

### 6. `lib/screens/game_screen.dart`
*   **Purpose:** To assemble the UI layout and connect it to the global state.
*   **Contents:**
    *   `GameScreen` stateless widget.
    *   Watches `GameState`.
    *   Builds the minimalist UI: AppBar (Hints & Refresh), Score Header, Current Input Display, calls `HexagonGrid`, and the Action Buttons Row (Delete, Shuffle, Enter).
    *   Handles local SnackBar display via `_showMessage()`.

### 7. `lib/widgets/hexagon_grid.dart`
*   **Purpose:** To house the complex, custom-drawn user interface components.
*   **Contents:**
    *   `HexagonGrid`: A layout widget using `LayoutBuilder` and mathematical offset calculations to stack one center and six outer hexagons.
    *   `HexagonWidget`: The individual interactive hexagon button component, managing tap gestures and visual spacing via `FractionallySizedBox`.
    *   `FlatTopHexagonClipper`: The `CustomClipper` drawing the exact path of the flat-topped hexagon.