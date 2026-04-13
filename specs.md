# Technical Feature Specifications: WordHive App

## 1. Overview
"WordHive" is a cross-platform word puzzle game (Web, iOS, and Android) inspired by the NYT Spelling Bee. The core mechanics involve users forming words from a 7-letter honeycomb grid, with a required center letter. The app features a pangram-first puzzle generation logic, progressive scoring, state persistence, and a hint system.

## 2. Technical Stack
*   **Framework:** Flutter (Dart)
*   **Target Platforms:** Web, iOS, Android
*   **State Management:** `provider` via `ChangeNotifier`
*   **Data Persistence:** `shared_preferences`
*   **UI/Design Aesthetic:** Minimalist.
    *   Primary Color: Golden Yellow (`#FFC107`)
    *   Background Color: Off-white/Light Grey (`#F8F9FA`)
    *   Font Family: Roboto or Montserrat

## 3. Data Models
### 3.1 `Puzzle`
Represents the core data for a single game instance.
*   `centerLetter` (String): The mandatory letter for every valid word.
*   `outerLetters` (List<String>): The 6 surrounding optional letters.
*   `validWords` (List<String>): The exhaustive list of all valid dictionary words for the current puzzle configuration.
*   `pangram` (String): The original 7-unique-letter word from which the puzzle was generated.
*   *Methods:* `toJson()` and `fromJson()` for shared preferences serialization.

### 3.2 `GameState` (ChangeNotifier)
Manages the application's global state and reactivity.
*   `currentPuzzle` (Puzzle?): The active puzzle.
*   `foundWords` (List<String>): Words the user has discovered during the session.
*   `currentInput` (String): The string currently being formed via tapping.
*   `score` (int): User's current calculated score.
*   `isLoading` (bool): UI state for async puzzle generation and loading.
*   `hintsRemaining` (int): Number of hints left (starts at 3).

## 4. Core Features & Logic
### 4.1 Dictionary Service
*   **Requirement:** Load and parse a JSON dictionary asset containing sample words.
*   **Implementation:** An async service method (`fetchDictionary()`) simulates fetching a mock JSON payload. The payload must include sufficient vocabulary (50-100 words minimum) with at least 5 "pangrams" to support successful puzzle generation.

### 4.2 Puzzle Generation Logic (`PuzzleGenerator`)
*   **Pangram-First Generation Workflow:** 
    1. Filter the entire dictionary to find words containing exactly 7 unique characters ("pangrams").
    2. Shuffle the pangrams list and select one.
    3. Extract its unique characters, shuffle them, and iteratively designate one as the `centerLetter`. The remaining 6 become the `outerLetters`.
    4. Filter the main dictionary to build the `validWords` list. A valid word must:
        *   Be at least 4 letters long.
        *   Contain the `centerLetter`.
        *   Use *only* letters available in the 7-letter pool.
    5. **Validation Threshold:** Check if `validWords.length > 35`. If true, return the `Puzzle` configuration. If false, continue iterating through potential center letters and pangrams until the condition is met. Fallback to an Exception if exhausted.

### 4.3 Honeycomb Grid UI Layout
*   **Component Structure:**
    *   **Custom Clipper (`FlatTopHexagonClipper`):** Extends `CustomClipper<Path>` to mathematically draw a perfect flat-top hexagon using Cartesian coordinates.
    *   **Hexagon Widget:** Wraps the clipper with a `FractionallySizedBox` (0.95 scale factor) to automatically create consistent visual padding/gaps between adjacent grid elements.
    *   **Responsive Grid (`HexagonGrid`):** Implements `LayoutBuilder` to dynamically scale the honeycomb grid. Width is constrained to a maximum of 400px (or 80% of screen width) for optimal desktop/mobile parity.
*   **Coordinate Math:** Grid positions are calculated based on a geometric center point (`centerX`, `centerY`). The 6 outer hexagons are positioned using precise mathematical offsets:
    *   Top: `(0, -h)`
    *   Top Right: `(0.75w, -h/2)`
    *   Bottom Right: `(0.75w, h/2)`
    *   Bottom: `(0, h)`
    *   Bottom Left: `(-0.75w, h/2)`
    *   Top Left: `(-0.75w, -h/2)`

### 4.4 Word Validation & Scoring System
*   **Input Validation:** When the user taps "Enter", the `submitWord()` method verifies:
    *   Word length is >= 4 (Returns "Too short!").
    *   Input contains the `centerLetter` (Returns "Missing center letter!").
    *   Input uses only valid letters (Returns "Invalid letters used!").
    *   Input exists in the `validWords` array (Returns "Not in word list!").
    *   Input is not already in `foundWords` (Returns "Already found!").
*   **Scoring Logic:**
    *   4-letter word = 1 point.
    *   >4-letter word = 1 point per letter (e.g., 5 letters = 5 points).
    *   Pangram (uses all 7 letters) = Standard length points + 7 bonus points.

### 4.5 Hint System
*   **Requirement:** Users are granted 3 hints per puzzle instance.
*   **Logic (`useHint()`):** 
    1. Verify remaining hints > 0 and filter `validWords` against `foundWords` to identify unfound words.
    2. Randomly select an unfound target word.
    3. Randomly select and return one of three hint types:
        *   **Length:** "Hint: One missing word is [X] letters long."
        *   **Starting Letter:** "Hint: One missing word starts with '[X]'."
        *   **Definition:** Placeholder string indicating definition integration (future scope: Free Dictionary API).
    4. Decrement the hint counter and trigger a state save.

### 4.6 State Persistence
*   **Requirement:** The game state must survive app restarts and backgrounding.
*   **Implementation:** Upon any state mutation (word found, hint used, new puzzle generated), the `_saveState()` method serializes and writes the following to device storage via `shared_preferences`:
    *   `current_puzzle` (JSON String encoded)
    *   `found_words` (List of Strings)
    *   `hints_remaining` (Integer)
*   **Initialization:** On `GameState` instantiation, the app attempts to read from `shared_preferences`. If a saved puzzle exists, it rehydrates the state and recalculates the score. Otherwise, it triggers a fresh puzzle generation.

## 5. View Layer Architecture
*   **Global Layout:** A unified `Scaffold` serving the main Game Screen.
*   **AppBar:** Contains the App Title, Hint IconButton (acting as a counter/trigger), and "New Puzzle" Refresh action.
*   **Status Header:** Displays progression (`foundWords.length` / `validWords.length`) alongside the current accumulated Score.
*   **Input Display:** A prominent text container echoing the user's `currentInput`.
*   **Interactive Grid:** The centered `HexagonGrid` driving letter input.
*   **Control Actions Area:** 
    *   `Delete` Button: Trims the last character from `currentInput`.
    *   `Shuffle` Button: Randomizes the visual order of `outerLetters`.
    *   `Enter` Button: Triggers validation and scoring.
*   **User Feedback System:** Implements `ScaffoldMessenger` SnackBars to deliver brief, non-blocking toast messages for validation errors, successful submissions, and hint readouts.