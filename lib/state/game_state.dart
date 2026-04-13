import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/puzzle.dart';
import '../services/puzzle_generator.dart';

class GameState extends ChangeNotifier {
  Puzzle? currentPuzzle;
  List<String> foundWords = [];
  String currentInput = "";
  int score = 0;
  bool isLoading = true;
  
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
    currentInput += letter.toUpperCase();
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
    final word = currentInput.toUpperCase();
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