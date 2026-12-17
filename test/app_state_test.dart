import 'package:flutter_test/flutter_test.dart';
import 'package:kosmoquiz/state/app_state.dart';

void main() {
  test('global state counts completed rounds and remembers the best score', () {
    final state = AppState();
    var notified = 0;
    state.addListener(() => notified++);
    state.recordQuizResult(6);
    state.recordQuizResult(9);
    state.recordQuizResult(2);
    expect(state.completedQuizzes, 3);
    expect(state.bestScore, 9);
    expect(notified, 3);
    state.dispose();
  });

  test('global state updates own question count only when changed', () {
    final state = AppState();
    var notified = 0;
    state.addListener(() => notified++);
    state.setOwnQuestionCount(3);
    state.setOwnQuestionCount(3);
    state.setOwnQuestionCount(1);
    expect(state.ownQuestionCount, 1);
    expect(notified, 2);
    state.dispose();
  });
}
