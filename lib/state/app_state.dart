import 'package:flutter/foundation.dart';

/// Global state shared between the home screen and the quiz screen.
/// Quiz statistics here describe the current signed-in app session.
/// Questions themselves are stored separately and persistently in SQLite.
class AppState extends ChangeNotifier {
  int _bestScore = 0;
  int _completedQuizzes = 0;
  int _ownQuestionCount = 0;

  int get bestScore => _bestScore;
  int get completedQuizzes => _completedQuizzes;
  int get ownQuestionCount => _ownQuestionCount;

  void recordQuizResult(int score) {
    if (score < 0 || score > 10) {
      throw ArgumentError.value(score, 'score', 'Wynik musi mieścić się od 0 do 10.');
    }
    _completedQuizzes++;
    if (score > _bestScore) _bestScore = score;
    notifyListeners();
  }

  /// Wyczyść liczniki po wylogowaniu, aby nie przenosić ich na inne konto.
  /// Pytania w SQLite pozostają zapisane lokalnie.
  void resetSession() {
    if (_bestScore == 0 && _completedQuizzes == 0 && _ownQuestionCount == 0) return;
    _bestScore = 0;
    _completedQuizzes = 0;
    _ownQuestionCount = 0;
    notifyListeners();
  }

  void setOwnQuestionCount(int count) {
    if (count < 0) throw ArgumentError.value(count, 'count');
    if (count == _ownQuestionCount) return;
    _ownQuestionCount = count;
    notifyListeners();
  }
}
