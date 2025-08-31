class Flashcard {
  final int? id;
  final String term;
  final String definition;
  final int setId;
  final double weight;
  final int correctAnswers;
  final int incorrectAnswers;
  final DateTime createdAt;
  final DateTime lastStudied;

  Flashcard({
    this.id,
    required this.term,
    required this.definition,
    required this.setId,
    this.weight = 1.0,
    this.correctAnswers = 0,
    this.incorrectAnswers = 0,
    DateTime? createdAt,
    DateTime? lastStudied,
  }) : createdAt = createdAt ?? DateTime.now(),
       lastStudied = lastStudied ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'term': term,
      'definition': definition,
      'set_id': setId,
      'weight': weight,
      'correct_answers': correctAnswers,
      'incorrect_answers': incorrectAnswers,
      'created_at': createdAt.toIso8601String(),
      'last_studied': lastStudied.toIso8601String(),
    };
  }

  factory Flashcard.fromMap(Map<String, dynamic> map) {
    return Flashcard(
      id: map['id'] as int?,
      term: map['term'] as String,
      definition: map['definition'] as String,
      setId: map['set_id'] as int,
      weight: map['weight'] as double,
      correctAnswers: map['correct_answers'] as int,
      incorrectAnswers: map['incorrect_answers'] as int,
      createdAt: DateTime.parse(map['created_at'] as String),
      lastStudied: DateTime.parse(map['last_studied'] as String),
    );
  }

  Flashcard copyWith({
    int? id,
    String? term,
    String? definition,
    int? setId,
    double? weight,
    int? correctAnswers,
    int? incorrectAnswers,
    DateTime? createdAt,
    DateTime? lastStudied,
  }) {
    return Flashcard(
      id: id ?? this.id,
      term: term ?? this.term,
      definition: definition ?? this.definition,
      setId: setId ?? this.setId,
      weight: weight ?? this.weight,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      incorrectAnswers: incorrectAnswers ?? this.incorrectAnswers,
      createdAt: createdAt ?? this.createdAt,
      lastStudied: lastStudied ?? this.lastStudied,
    );
  }

  double get errorRate {
    final totalAnswers = correctAnswers + incorrectAnswers;
    if (totalAnswers == 0) return 0.0;
    return incorrectAnswers / totalAnswers;
  }

  bool get isProblemWord => errorRate > 0.5 && (correctAnswers + incorrectAnswers) > 2;
}