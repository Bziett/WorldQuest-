class SpeedRunScoreUpdate {
  const SpeedRunScoreUpdate({
    required this.scoreDelta,
    required this.score,
    required this.combo,
    required this.correctCount,
    required this.wrongCount,
  });

  final int scoreDelta;
  final int score;
  final int combo;
  final int correctCount;
  final int wrongCount;
}

SpeedRunScoreUpdate resolveSpeedRunScore({
  required bool isCorrect,
  required int currentScore,
  required int currentCombo,
  required int currentCorrect,
  required int currentWrong,
}) {
  int score = currentScore;
  int combo = currentCombo;
  int correct = currentCorrect;
  int wrong = currentWrong;
  int delta = 0;

  if (isCorrect) {
    combo += 1;
    delta = 10 + combo * 2;
    score += delta;
    correct += 1;
  } else {
    combo = 0;
    wrong += 1;
  }

  return SpeedRunScoreUpdate(
    scoreDelta: delta,
    score: score,
    combo: combo,
    correctCount: correct,
    wrongCount: wrong,
  );
}

int resolveSpeedRunGems(int score) {
  return score ~/ 20;
}
