import 'package:wordquest/shared/models/quiz_models.dart';

class BattleState {
  const BattleState({
    this.session,
    this.currentIndex = 0,
    this.score = 0,
    this.combo = 0,
    this.hearts = 3,
    this.correctCount = 0,
    this.wrongCount = 0,
    this.skippedCount = 0,
    this.selectedAnswer,
    this.showFeedback = false,
    this.lastAnswerCorrect = false,
    this.isLocked = false,
    this.isFinishing = false,
    this.errorMessage,
  });

  final QuizSession? session;
  final int currentIndex;
  final int score;
  final int combo;
  final int hearts;
  final int correctCount;
  final int wrongCount;
  final int skippedCount;
  
  final String? selectedAnswer;
  final bool showFeedback;
  final bool lastAnswerCorrect;
  final bool isLocked;
  final bool isFinishing;
  final String? errorMessage;

  bool get isBoss => session?.mode == QuizMode.boss;

  SessionQuestionEntry? get currentEntry {
    if (session == null || currentIndex < 0 || currentIndex >= session!.entries.length) {
      return null;
    }
    return session!.entries[currentIndex];
  }

  bool get isLastQuestion {
    if (session == null) return true;
    return currentIndex >= session!.entries.length - 1;
  }

  BattleState copyWith({
    QuizSession? session,
    int? currentIndex,
    int? score,
    int? combo,
    int? hearts,
    int? correctCount,
    int? wrongCount,
    int? skippedCount,
    String? selectedAnswer,
    bool? showFeedback,
    bool? lastAnswerCorrect,
    bool? isLocked,
    bool? isFinishing,
    String? errorMessage,
  }) {
    return BattleState(
      session: session ?? this.session,
      currentIndex: currentIndex ?? this.currentIndex,
      score: score ?? this.score,
      combo: combo ?? this.combo,
      hearts: hearts ?? this.hearts,
      correctCount: correctCount ?? this.correctCount,
      wrongCount: wrongCount ?? this.wrongCount,
      skippedCount: skippedCount ?? this.skippedCount,
      selectedAnswer: selectedAnswer ?? this.selectedAnswer,
      showFeedback: showFeedback ?? this.showFeedback,
      lastAnswerCorrect: lastAnswerCorrect ?? this.lastAnswerCorrect,
      isLocked: isLocked ?? this.isLocked,
      isFinishing: isFinishing ?? this.isFinishing,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
