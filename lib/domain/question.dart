class Question {
  final int? id;
  final String text;
  final List<String> answers;
  final int correctIndex;
  final bool builtIn;

  Question({this.id, required this.text, required List<String> answers,
    required this.correctIndex, this.builtIn = false})
      : answers = List.unmodifiable(answers) {
    final error = validate(text, answers, correctIndex);
    if (error != null) throw ArgumentError(error);
  }

  static String? validate(String text, List<String> answers, int? correct) {
    if (text.trim().isEmpty) return 'Wpisz treść pytania.';
    if (text.trim().length > 300) return 'Pytanie może mieć maksymalnie 300 znaków.';
    if (answers.length != 4 || answers.any((a) => a.trim().isEmpty)) {
      return 'Wpisz wszystkie cztery odpowiedzi.';
    }
    if (answers.any((a) => a.trim().length > 120)) {
      return 'Odpowiedź może mieć maksymalnie 120 znaków.';
    }
    if (answers.map((a) => a.trim().toLowerCase()).toSet().length != 4) {
      return 'Odpowiedzi muszą się różnić.';
    }
    if (correct == null || correct < 0 || correct > 3) {
      return 'Wskaż jedną poprawną odpowiedź.';
    }
    return null;
  }

  factory Question.fromMap(Map<String, Object?> m) => Question(
    id: m['id'] as int, text: m['text'] as String,
    answers: [for (var i = 0; i < 4; i++) m['a$i'] as String],
    correctIndex: m['correct_index'] as int, builtIn: m['built_in'] == 1,
  );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id, 'text': text.trim(),
    for (var i = 0; i < 4; i++) 'a$i': answers[i].trim(),
    'correct_index': correctIndex, 'built_in': builtIn ? 1 : 0,
  };
}
