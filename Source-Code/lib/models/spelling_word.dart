enum Difficulty {
  easy('Easy'),
  medium('Medium'),
  hard('Hard');

  const Difficulty(this.label);
  final String label;

  static Difficulty fromString(String value) {
    return Difficulty.values.firstWhere(
      (d) => d.name == value,
      orElse: () => Difficulty.easy,
    );
  }
}

class SpellingWord {
  const SpellingWord({
    required this.word,
    required this.difficulty,
    required this.category,
    required this.phonetic,
    required this.definition,
    required this.exampleSentence,
    required this.hint,
  });

  final String word;
  final Difficulty difficulty;
  final String category;
  final String phonetic;
  final String definition;
  final String exampleSentence;
  final String hint;

  /// Returns the example sentence with the target word masked out.
  String get maskedSentence {
    final pattern = RegExp(RegExp.escape(word), caseSensitive: false);
    final blanks = '_' * word.length;
    return exampleSentence.replaceAll(pattern, blanks);
  }

  /// Returns a progressive clue showing the first and last letters.
  String get letterClue {
    if (word.length <= 2) return word;
    final middle = '• ' * (word.length - 2);
    return '${word[0].toUpperCase()} $middle${word[word.length - 1]}';
  }
}

class PracticeRecord {
  const PracticeRecord({
    required this.word,
    required this.userInput,
    required this.isCorrect,
    required this.difficulty,
    required this.timestamp,
  });

  final String word;
  final String userInput;
  final bool isCorrect;
  final Difficulty difficulty;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => {
        'word': word,
        'userInput': userInput,
        'isCorrect': isCorrect,
        'difficulty': difficulty.name,
        'timestamp': timestamp.toIso8601String(),
      };

  factory PracticeRecord.fromJson(Map<String, dynamic> json) {
    return PracticeRecord(
      word: json['word'] as String? ?? '',
      userInput: json['userInput'] as String? ?? '',
      isCorrect: json['isCorrect'] as bool? ?? false,
      difficulty: Difficulty.fromString(json['difficulty'] as String? ?? 'easy'),
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
