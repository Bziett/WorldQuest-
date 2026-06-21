import 'package:wordquest/shared/models/world_models.dart';

class BattleSetup {
  const BattleSetup({
    required this.categoryCode,
    required this.difficultyId,
    required this.limit,
    required this.isBoss,
  });

  final String categoryCode;
  final int? difficultyId;
  final int limit;
  final bool isBoss;
}

BattleSetup resolveBattleSetup({
  required World world,
  required WorldNode node,
}) {
  final bool isBoss = node.nodeType == NodeType.boss;
  return BattleSetup(
    categoryCode: 'vocab',
    difficultyId: null,
    limit: isBoss ? 15 : 7,
    isBoss: isBoss,
  );
}

class BattleScoreUpdate {
  const BattleScoreUpdate({
    required this.scoreDelta,
    required this.score,
    required this.combo,
    required this.correctCount,
    required this.wrongCount,
    required this.hearts,
  });

  final int scoreDelta;
  final int score;
  final int combo;
  final int correctCount;
  final int wrongCount;
  final int hearts;
}

BattleScoreUpdate resolveBattleScore({
  required bool isBoss,
  required bool isCorrect,
  required int currentScore,
  required int currentCombo,
  required int currentCorrect,
  required int currentWrong,
  required int currentHearts,
}) {
  int score = currentScore;
  int combo = currentCombo;
  int correct = currentCorrect;
  int wrong = currentWrong;
  int hearts = currentHearts;
  int delta = 0;

  if (isCorrect) {
    correct += 1;
    if (isBoss) {
      delta = 15;
    } else {
      combo += 1;
      delta = 10 + combo * 2;
    }
    score += delta;
  } else {
    wrong += 1;
    if (isBoss) {
      hearts = (hearts - 1).clamp(0, 3).toInt();
    } else {
      combo = 0;
    }
  }

  return BattleScoreUpdate(
    scoreDelta: delta,
    score: score,
    combo: combo,
    correctCount: correct,
    wrongCount: wrong,
    hearts: hearts,
  );
}

class BattleOutcome {
  const BattleOutcome({required this.passed, required this.rank});

  final bool passed;
  final String? rank;
}

BattleOutcome resolveBattleOutcome({
  required bool isBoss,
  required int totalQuestions,
  required int correctCount,
  required int hearts,
}) {
  final double ratio = totalQuestions == 0 ? 0 : correctCount / totalQuestions;
  final int requiredCorrect = isBoss ? (totalQuestions * 0.7).ceil() : 0;
  final bool passed = !isBoss || correctCount >= requiredCorrect;

  String? rank;
  if (isBoss) {
    if (ratio >= 0.9) {
      rank = 'S';
    } else if (ratio >= 0.7) {
      rank = 'A';
    } else if (ratio >= 0.5) {
      rank = 'B';
    } else {
      rank = 'C';
    }
  }

  return BattleOutcome(passed: passed, rank: rank);
}
