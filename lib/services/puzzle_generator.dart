import '../models/puzzle.dart';
import 'dictionary_service.dart';

class PuzzleGenerator {
  final DictionaryService _dictService = DictionaryService();

  Future<Puzzle> generatePuzzle() async {
    List<String> dict = await _dictService.fetchDictionary();

    List<String> pangrams = dict.where((word) {
      return word.split('').toSet().length == 7;
    }).toList();

    if (pangrams.isEmpty) throw Exception("No pangrams found in dictionary.");

    pangrams.shuffle();

    for (String pangram in pangrams) {
      List<String> uniqueLetters = pangram.split('').toSet().toList();
      uniqueLetters.shuffle();

      for (String centerLetter in uniqueLetters) {
        List<String> outerLetters = uniqueLetters.where((l) => l != centerLetter).toList();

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