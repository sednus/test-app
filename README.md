# 🐝 WordHive - Flutter Word Puzzle Game

WordHive is a minimalist, cross-platform word puzzle game inspired by the NYT Spelling Bee. Players are challenged to find as many words as possible using a 7-letter honeycomb grid, with the requirement that every word must include the center letter.

## 🚀 Features
*   **Pangram-First Puzzle Generation:** Guarantees every generated puzzle is solvable, has at least one pangram (a word using all 7 letters), and yields a minimum of 35 valid words.
*   **Responsive Honeycomb UI:** Custom mathematical hexagon clipping (`CustomClipper`) and responsive layout scaling for Web, iOS, and Android.
*   **State Persistence:** Seamlessly saves the current puzzle, score, and found words locally using `shared_preferences`. The game survives app restarts.
*   **Hint System:** Intelligent hints that randomly provide word length, starting letters, or definitions for unfound words.
*   **Robust State Management:** Built with Flutter `Provider` (`ChangeNotifier`) for reactive, decoupled logic.

## 🛠 Technical Stack
*   **Framework:** Flutter (Dart)
*   **State Management:** `provider`
*   **Local Storage:** `shared_preferences`
*   **Design Aesthetic:** Minimalist Golden Yellow (`#FFC107`) and Light Grey (`#F8F9FA`).

## 📂 Project Structure
```text
word_hive/
├── assets/
│   └── data/
│       └── dictionary.json         # Master dictionary for word validation
├── lib/
│   ├── models/
│   │   └── puzzle.dart             # Core Puzzle data model
│   ├── services/
│   │   ├── dictionary_service.dart # Handles asset loading and parsing
│   │   └── puzzle_generator.dart   # Generates valid 7-letter Hive configurations
│   ├── state/
│   │   └── game_state.dart         # Global provider, scoring, and input handling
│   ├── screens/
│   │   └── game_screen.dart        # Main UI Scaffold and controls
│   ├── widgets/
│   │   └── hexagon_grid.dart       # Responsive honeycomb layout & clippers
│   └── main.dart                   # Entry point and Theme data
└── pubspec.yaml
```

## 🏁 Getting Started
1. **Ensure Flutter is installed:** (Version 3.0.0 or higher recommended).
2. **Clone the repository.**
3. **Install dependencies:**
   ```bash
   flutter pub get
   ```
4. **Run the application:**
   ```bash
   flutter run
   ```

## 🧪 Quality Assurance
*   Case sensitivity exploits have been patched in the latest release (all inputs are normalized to uppercase).
*   Bonus logic validates the exact unique character count (requires 7 unique letters for the +7 Pangram bonus).
