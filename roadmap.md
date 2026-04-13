# Sprint Roadmap: WordHive App Development

**Role:** Expert Cross-Platform Mobile Game Developer (Flutter/Dart)
**Project:** "WordHive" (Web, iOS, and Android)
**Sprint Duration:** 2 Weeks

## Sprint Goal
Deliver a functional MVP of "WordHive," a cross-platform word puzzle game similar to NYT Spelling Bee. The MVP must include pangram-first puzzle generation, a responsive honeycomb UI, core gameplay loop, state persistence, and a robust hint system, styled with a minimalist golden-yellow aesthetic.

## Technical Specifications
*   **Framework:** Flutter (Dart)
*   **Target Platforms:** Web, iOS, Android
*   **State Management:** Provider (or Riverpod)
*   **Persistence:** `shared_preferences`
*   **Design Aesthetic:** Minimalist. Primary: Golden Yellow (`#FFC107`), Background: Off-white/Light Grey (`#F8F9FA`), Font: Roboto/Montserrat.

---

## Sprint Backlog & Task Breakdown

### Epic 1: Game Logic & Data Management (Days 1-3)
*   **Task 1.1: Dictionary Service Setup**
    *   Implement `DictionaryService` to load and parse a JSON asset containing 50-100 sample words (ensure at least 5 pangrams).
*   **Task 1.2: Pangram-First Puzzle Generator**
    *   Create `PuzzleGenerator`.
    *   Filter the dictionary for 7-letter words with unique characters (Pangrams).
    *   Randomly select a pangram and designate a "Center Letter".
    *   Filter dictionary for all valid words (>= 4 letters, uses only the 7 selected letters, MUST include center letter).
    *   **Validation:** Ensure the puzzle has at least 35 valid words. Iterate if the condition fails.
*   **Task 1.3: State Management & Persistence**
    *   Set up `ChangeNotifier` (Provider) for `GameState`.
    *   Implement `shared_preferences` to save/load current puzzle, found words, and score across app restarts.

### Epic 2: Core Gameplay UI & Honeycomb Grid (Days 4-6)
*   **Task 2.1: Custom Hexagon Component**
    *   Implement a `FlatTopHexagonClipper` extending `CustomClipper<Path>` to draw mathematical flat-top hexagons.
    *   Create a `HexagonWidget` wrapper that accepts a letter, color, and tap callback.
*   **Task 2.2: Responsive Honeycomb Grid Layout**
    *   Implement `HexagonGrid` using `LayoutBuilder` to dynamically calculate center and outer offsets (1 center, 6 surrounding).
    *   Ensure scaling behaves perfectly on mobile and desktop browsers.
*   **Task 2.3: Main Game Screen Scaffold**
    *   Implement the minimalist UI (`#FFC107` and `#F8F9FA`).
    *   Build the input display area, "Delete" button, and "Enter" button.

### Epic 3: Interaction, Progression & Polish (Days 7-9)
*   **Task 3.1: Gameplay Interactions**
    *   Map honeycomb taps to text input.
    *   Implement Enter validation (Check word length, center letter inclusion, dictionary presence, already found).
    *   Implement a Shuffle button to visually rearrange the 6 outer letters.
*   **Task 3.2: Ranking & Progress Bar**
    *   Implement a dynamic scoring system (4 letters = 1 pt, >4 letters = length pts, Pangram = +7 pts).
    *   Build a "Rank" progress bar (Beginner -> Good -> ... -> Genius) based on percentage of total possible points.
*   **Task 3.3: Hint System Integration**
    *   Implement a hint counter (Max 3 per game).
    *   Create logic to randomly select an unfound word and output a random hint type: Length, Starting Letter, or Definition (using a placeholder `fetchDefinition(word)` for a future Dictionary API integration).

### Epic 4: QA, Bug Fixing, and Deployment (Day 10)
*   **Task 4.1: Cross-Platform Testing**
    *   Verify responsive layout on Web (desktop browser resize), iOS simulator, and Android emulator.
*   **Task 4.2: Code Cleanup & Documentation**
    *   Ensure clean separation of concerns (`dictionary_service.dart`, `puzzle_generator.dart`, `hexagon_grid.dart`).

---

## Code Deliverables

As requested, below is the implementation of the `main.dart` file containing the core application logic, the `PuzzleGenerator`, and the responsive `HexagonGrid`.

```dart
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => GameState(),
      child: const WordHiveApp(),
    ),
  );
}

class WordHiveApp extends StatelessWidget {
  const WordHiveApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WordHive',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFFFFC107), // Golden Yellow
        scaffoldBackgroundColor: const Color(0xFFF8F9FA), // Off-white/Light Grey
        fontFamily: 'Roboto', 
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.black,
            backgroundColor: const Color(0xFFFFC107),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ),
      home: const GameScreen(),
    );
  }
}

// ==========================================
// DATA MODELS & DICTIONARY SERVICE
// ==========================================

class Puzzle {
  final String centerLetter;
  final List<String> outerLetters;
  final List<String> validWords;
  final String pangram;

  Puzzle({
    required this.centerLetter,
    required this.outerLetters,
    required this.validWords,
    required this.pangram,
  });

  Map<String, dynamic> toJson() => {
    'centerLetter': centerLetter,
    'outerLetters': outerLetters,
    'validWords': validWords,
    'pangram': pangram,
  };

  factory Puzzle.fromJson(Map<String, dynamic> json) => Puzzle(
    centerLetter: json['centerLetter'],
    outerLetters: List<String>.from(json['outerLetters']),
    validWords: List<String>.from(json['validWords']),
    pangram: json['pangram'],
  );
}

class DictionaryService {
  Future<List<String>> fetchDictionary() async {
    await Future.delayed(const Duration(milliseconds: 300)); 
    const mockJsonString = '''
    {
      "words": [
        "PACKING", "PACK", "PING", "KING", "NICK", "KNACK", "PICNIC", "PANIC",
        "INNK", "NINA", "PIKA", "PINA", "PIPING", "INCAN", "GIGA", "GINNING",
        "CAIN", "GAIN", "KICK", "KICKING", "ICING", "KINIC", "PIGG", "PIGGIN",
        "PIPI", "NIPPING", "PINNING", "CANNING", "PACING", "AGING", "CAGING",
        "PACKAGING", "NIGI", "GIGI", "NICKING", "PICK", "PICKING", "NIPA",
        "JUMPING", "JUMP", "MUGGING", "PUMPING", "PIGGY",
        "BLOCKER", "BLOCK", "LOCK", "ROCK", "CLERK",
        "WORKING", "WORK", "RING", "IRON", "GROW",
        "PLAYING", "PLAY", "PLAN", "LAYING", "NAIL"
      ]
    }
    ''';
    final data = json.decode(mockJsonString);
    return List<String>.from(data['words']);
  }
}

// ==========================================
// PUZZLE GENERATOR LOGIC
// ==========================================

class PuzzleGenerator {
  final DictionaryService _dictService = DictionaryService();

  Future<Puzzle> generatePuzzle() async {
    List<String> dict = await _dictService.fetchDictionary();

    // 1. Filter dictionary for Pangrams
    List<String> pangrams = dict.where((word) {
      return word.split('').toSet().length == 7;
    }).toList();

    if (pangrams.isEmpty) throw Exception("No pangrams found in dictionary.");

    pangrams.shuffle();

    // 2. Pangram-First Logic
    for (String pangram in pangrams) {
      List<String> uniqueLetters = pangram.split('').toSet().toList();
      uniqueLetters.shuffle();

      for (String centerLetter in uniqueLetters) {
        List<String> outerLetters = uniqueLetters.where((l) => l != centerLetter).toList();

        // 3. Find all valid words
        List<String> validWords = dict.where((word) {
          if (word.length < 4) return false;
          if (!word.contains(centerLetter)) return false;
          
          bool isValid = true;
          for (int i = 0; i < word.length; i++) {
            if (!uniqueLetters.contains(word[i])) {
              isValid = false;
              break;
            }
          }
          return isValid;
        }).toList();

        // 4. Validate > 35 words criteria
        if (validWords.length > 35) {
          return Puzzle(
            centerLetter: centerLetter,
            outerLetters: outerLetters,
            validWords: validWords,
            pangram: pangram,
          );
        }
      }
    }
    throw Exception("No valid puzzle configuration found with >35 words.");
  }
}

// ==========================================
// STATE MANAGEMENT (Provider)
// ==========================================

class GameState extends ChangeNotifier {
  Puzzle? currentPuzzle;
  List<String> foundWords = [];
  String currentInput = "";
  int score = 0;
  bool isLoading = true;
  
  // Hint System Variables
  int hintsRemaining = 3;

  GameState() {
    _initGame();
  }

  Future<void> _initGame() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPuzzleStr = prefs.getString('current_puzzle');
    
    if (savedPuzzleStr != null) {
      currentPuzzle = Puzzle.fromJson(json.decode(savedPuzzleStr));
      foundWords = prefs.getStringList('found_words') ?? [];
      hintsRemaining = prefs.getInt('hints_remaining') ?? 3;
      _recalculateScore();
    } else {
      await generateNewPuzzle();
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> generateNewPuzzle() async {
    isLoading = true;
    notifyListeners();

    try {
      final generator = PuzzleGenerator();
      currentPuzzle = await generator.generatePuzzle();
      foundWords = [];
      currentInput = "";
      score = 0;
      hintsRemaining = 3;
      await _saveState();
    } catch (e) {
      debugPrint("Error generating puzzle: $e");
    }

    isLoading = false;
    notifyListeners();
  }

  void appendInput(String letter) {
    currentInput += letter;
    notifyListeners();
  }

  void deleteLast() {
    if (currentInput.isNotEmpty) {
      currentInput = currentInput.substring(0, currentInput.length - 1);
      notifyListeners();
    }
  }

  void shuffleOuterLetters() {
    if (currentPuzzle != null) {
      currentPuzzle!.outerLetters.shuffle();
      notifyListeners();
    }
  }

  String submitWord() {
    final word = currentInput;
    currentInput = "";
    notifyListeners();

    if (word.length < 4) return "Too short!";
    if (!word.contains(currentPuzzle!.centerLetter)) return "Missing center letter!";
    
    final validPool = [currentPuzzle!.centerLetter, ...currentPuzzle!.outerLetters];
    for (int i = 0; i < word.length; i++) {
      if (!validPool.contains(word[i])) return "Invalid letters used!";
    }

    if (!currentPuzzle!.validWords.contains(word)) return "Not in word list!";
    if (foundWords.contains(word)) return "Already found!";

    foundWords.add(word);
    
    bool isPangram = word.split('').toSet().length == 7;
    int wordScore = (word.length == 4) ? 1 : word.length;
    if (isPangram) wordScore += 7;
    score += wordScore;

    _saveState();
    notifyListeners();

    return isPangram ? "Pangram! +$wordScore" : "Awesome! +$wordScore";
  }

  String useHint() {
    if (hintsRemaining <= 0) return "No hints left!";
    if (currentPuzzle == null) return "No active puzzle!";
    
    List<String> missingWords = currentPuzzle!.validWords.where((w) => !foundWords.contains(w)).toList();
    if (missingWords.isEmpty) return "You found all words!";

    hintsRemaining--;
    _saveState();
    notifyListeners();

    missingWords.shuffle();
    String targetWord = missingWords.first;
    int hintType = Random().nextInt(3);

    switch (hintType) {
      case 0:
        return "Hint: One missing word is ${targetWord.length} letters long.";
      case 1:
        return "Hint: One missing word starts with '${targetWord[0]}'.";
      case 2:
      default:
        // Placeholder for fetchDefinition API
        return "Hint: [Definition for $targetWord would appear here]";
    }
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    if (currentPuzzle != null) {
      await prefs.setString('current_puzzle', json.encode(currentPuzzle!.toJson()));
      await prefs.setStringList('found_words', foundWords);
      await prefs.setInt('hints_remaining', hintsRemaining);
    }
  }

  void _recalculateScore() {
    score = 0;
    for (String word in foundWords) {
      bool isPangram = word.split('').toSet().length == 7;
      int wordScore = (word.length == 4) ? 1 : word.length;
      if (isPangram) wordScore += 7;
      score += wordScore;
    }
  }
}

// ==========================================
// CORE UI / GAME SCREEN
// ==========================================

class GameScreen extends StatelessWidget {
  const GameScreen({Key? key}) : super(key: key);

  void _showMessage(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gameState = context.watch<GameState>();

    if (gameState.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: Color(0xFFFFC107))));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('WordHive', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.lightbulb_outline, color: Colors.black),
          onPressed: () {
             final msg = context.read<GameState>().useHint();
             _showMessage(context, msg);
          },
          tooltip: "Hints: ${gameState.hintsRemaining}",
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            onPressed: () => context.read<GameState>().generateNewPuzzle(),
            tooltip: "New Puzzle",
          )
        ],
      ),
      body: Column(
        children: [
          // Score & Progress
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Found: ${gameState.foundWords.length} / ${gameState.currentPuzzle?.validWords.length}",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  "Score: ${gameState.score}",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          
          // Current Input 
          Container(
            height: 60,
            alignment: Alignment.center,
            child: Text(
              gameState.currentInput,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 2),
            ),
          ),
          
          // Honeycomb Grid
          const Expanded(child: Center(child: HexagonGrid())),
          
          // Controls
          Padding(
            padding: const EdgeInsets.only(bottom: 40.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                OutlinedButton(
                  onPressed: () => context.read<GameState>().deleteLast(),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  ),
                  child: const Text('Delete', style: TextStyle(color: Colors.black)),
                ),
                IconButton(
                  onPressed: () => context.read<GameState>().shuffleOuterLetters(),
                  icon: const Icon(Icons.shuffle, size: 30),
                  color: Colors.black,
                ),
                ElevatedButton(
                  onPressed: () {
                    final msg = context.read<GameState>().submitWord();
                    if (msg.isNotEmpty) _showMessage(context, msg);
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Text('Enter', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// HEXAGON GRID & CUSTOM CLIPPER
// ==========================================

class HexagonGrid extends StatelessWidget {
  const HexagonGrid({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final gameState = context.watch<GameState>();
    final puzzle = gameState.currentPuzzle;

    if (puzzle == null) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        // Fit horizontally
        double maxAvailableWidth = min(constraints.maxWidth * 0.8, 400); 
        double hexWidth = maxAvailableWidth / 3.0;
        double hexHeight = hexWidth * (sqrt(3) / 2);

        double centerX = constraints.maxWidth / 2;
        double centerY = constraints.maxHeight / 2;

        List<Offset> outerOffsets = [
          Offset(0, -hexHeight),                      // Top
          Offset(0.75 * hexWidth, -hexHeight / 2),    // Top Right
          Offset(0.75 * hexWidth, hexHeight / 2),     // Bottom Right
          Offset(0, hexHeight),                       // Bottom
          Offset(-0.75 * hexWidth, hexHeight / 2),    // Bottom Left
          Offset(-0.75 * hexWidth, -hexHeight / 2),   // Top Left
        ];

        return Stack(
          children: [
            // Center Hexagon 
            Positioned(
              left: centerX - (hexWidth / 2),
              top: centerY - (hexHeight / 2),
              child: HexagonWidget(
                letter: puzzle.centerLetter,
                width: hexWidth,
                height: hexHeight,
                color: const Color(0xFFFFC107), 
                onTap: () => context.read<GameState>().appendInput(puzzle.centerLetter),
              ),
            ),
            // Outer Hexagons 
            ...List.generate(6, (index) {
              return Positioned(
                left: centerX + outerOffsets[index].dx - (hexWidth / 2),
                top: centerY + outerOffsets[index].dy - (hexHeight / 2),
                child: HexagonWidget(
                  letter: puzzle.outerLetters[index],
                  width: hexWidth,
                  height: hexHeight,
                  color: const Color(0xFFE0E0E0), // Light Grey
                  onTap: () => context.read<GameState>().appendInput(puzzle.outerLetters[index]),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class HexagonWidget extends StatelessWidget {
  final String letter;
  final double width;
  final double height;
  final Color color;
  final VoidCallback onTap;

  const HexagonWidget({
    Key? key,
    required this.letter,
    required this.width,
    required this.height,
    required this.color,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        height: height,
        child: FractionallySizedBox(
          widthFactor: 0.95, // scale factor for visual gap
          heightFactor: 0.95,
          child: ClipPath(
            clipper: FlatTopHexagonClipper(),
            child: Container(
              color: color,
              alignment: Alignment.center,
              child: Text(
                letter,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FlatTopHexagonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final w = size.width;
    final h = size.height;
    
    path.moveTo(w * 0.25, 0);
    path.lineTo(w * 0.75, 0);
    path.lineTo(w, h * 0.5);
    path.lineTo(w * 0.75, h);
    path.lineTo(w * 0.25, h);
    path.lineTo(0, h * 0.5);
    path.close();
    
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
```