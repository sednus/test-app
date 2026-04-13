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
