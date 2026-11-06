import 'question.dart';

class QuizSession {
  final List<Question> questions;
  int index = 0;
  int score = 0;
  int? selectedIndex;
  bool finished = false;
  QuizSession(List<Question> questions) : questions = List.unmodifiable(questions) {
    if (questions.isEmpty) throw ArgumentError('Brak pytań.');
  }
  Question get current => questions[index];
  bool get answered => selectedIndex != null;
  bool get correct => selectedIndex == current.correctIndex;
  bool answer(int selection) {
    if (finished || answered || selection < 0 || selection > 3) return false;
    selectedIndex = selection;
    if (correct) score++;
    return true;
  }
  bool next() {
    if (finished || !answered) return false;
    if (index == questions.length - 1) {
      finished = true;
    } else {
      index++;
      selectedIndex = null;
    }
    return true;
  }
}
