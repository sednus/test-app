import 'dart:convert';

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