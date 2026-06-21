import 'package:wordquest/shared/models/quiz_models.dart';

class SpeedRunState {
  const SpeedRunState({
    this.session,
    this.currentIndex = 0,
    this.score = 0,
    this.combo = 0,
    this.secondsLeft = 60,
    this.totalSeconds = 60,
    this.correctCount = 0,
    this.wrongCount = 0,
    this.skippedCount = 0,
    this.isLocked = false,
    this.isFinishing = false,
    this.errorMessage,
  });

  final QuizSession? session;
  final int currentIndex;
  final int score;
  final int combo;
  final int secondsLeft;
  final int totalSeconds;
  final int correctCount;
  final int wrongCount;
  final int skippedCount;

  final bool isLocked;
  final bool isFinishing;
  final String? errorMessage;

  SessionQuestionEntry? get currentEntry {
    if (session == null ||
        currentIndex < 0 ||
        currentIndex >= session!.entries.length) {
      return null;
    }
    return session!.entries[currentIndex];
  }

  bool get isLastQuestion {
    if (session == null) return true;
    return currentIndex >= session!.entries.length - 1;
  }

  SpeedRunState copyWith({
    QuizSession? session,
    int? currentIndex,
    int? score,
    int? combo,
    int? secondsLeft,
    int? totalSeconds,
    int? correctCount,
    int? wrongCount,
    int? skippedCount,
    bool? isLocked,
    bool? isFinishing,
    String? errorMessage,
  }) {
    return SpeedRunState(
      session: session ?? this.session,
      currentIndex: currentIndex ?? this.currentIndex,
      score: score ?? this.score,
      combo: combo ?? this.combo,
      secondsLeft: secondsLeft ?? this.secondsLeft,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      correctCount: correctCount ?? this.correctCount,
      wrongCount: wrongCount ?? this.wrongCount,
      skippedCount: skippedCount ?? this.skippedCount,
      isLocked: isLocked ?? this.isLocked,
      isFinishing: isFinishing ?? this.isFinishing,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
