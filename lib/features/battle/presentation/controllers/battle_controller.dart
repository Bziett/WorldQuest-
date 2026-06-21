import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wordquest/shared/data/quiz_providers.dart';
import 'package:wordquest/shared/models/quiz_models.dart';
import 'package:wordquest/shared/models/world_models.dart';
import 'battle_rules.dart';
import 'battle_state.dart';

final AutoDisposeAsyncNotifierProvider<BattleController, BattleState>
battleControllerProvider =
    AsyncNotifierProvider.autoDispose<BattleController, BattleState>(
      BattleController.new,
    );

class BattleController extends AutoDisposeAsyncNotifier<BattleState> {
  @override
  FutureOr<BattleState> build() {
    return const BattleState();
  }

  Future<void> startBattle({
    required World world,
    required WorldNode node,
  }) async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      final BattleSetup setup = resolveBattleSetup(world: world, node: node);
      final questions = await ref
          .read(questionRepositoryProvider)
          .fetchQuestions(
            mode: setup.isBoss ? QuizMode.boss : QuizMode.battle,
            worldId: world.id,
            nodeId: node.id,
            categoryCode: setup.categoryCode,
            difficultyId: setup.difficultyId,
            limit: setup.limit,
          );

      questions.shuffle();
      final shuffledQuestions = questions
          .map((question) => question.copyWithShuffledChoices())
          .toList();

      if (questions.isEmpty) {
        throw Exception('Chua co cau hoi cho round nay.');
      }

      final session = await ref
          .read(quizSessionRepositoryProvider)
          .startSession(
            mode: setup.isBoss ? QuizMode.boss : QuizMode.battle,
            worldId: world.id,
            nodeId: node.id,
            questions: shuffledQuestions,
          );

      return BattleState(
        session: session,
        hearts: setup.isBoss ? 3 : 0,
        currentIndex: 0,
      );
    });
  }

  Future<void> submitAnswer(String choice) async {
    final currentState = state.valueOrNull;
    if (currentState == null ||
        currentState.isLocked ||
        currentState.showFeedback) {
      return;
    }

    final entry = currentState.currentEntry;
    if (entry == null) return;

    final isCorrect =
        normalizeAnswer(choice) == normalizeAnswer(entry.question.answer);
    final isBoss = currentState.isBoss;
    final BattleScoreUpdate scoreUpdate = resolveBattleScore(
      isBoss: isBoss,
      isCorrect: isCorrect,
      currentScore: currentState.score,
      currentCombo: currentState.combo,
      currentCorrect: currentState.correctCount,
      currentWrong: currentState.wrongCount,
      currentHearts: currentState.hearts,
    );

    state = AsyncValue.data(
      currentState.copyWith(
        isLocked: true,
        showFeedback: true,
        selectedAnswer: choice,
        lastAnswerCorrect: isCorrect,
      ),
    );

    try {
      await ref
          .read(quizSessionRepositoryProvider)
          .recordAnswer(
            entry: entry,
            rawAnswer: choice,
            isCorrect: isCorrect,
            scoreDelta: scoreUpdate.scoreDelta,
          );

      final BattleState updatedState = state.value!;
      final bool isLast = updatedState.isLastQuestion;

      state = AsyncValue.data(
        updatedState.copyWith(
          isLocked: false,
          correctCount: scoreUpdate.correctCount,
          wrongCount: scoreUpdate.wrongCount,
          score: scoreUpdate.score,
          combo: scoreUpdate.combo,
          hearts: scoreUpdate.hearts,
          isFinishing: isLast,
        ),
      );
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  void advance() {
    final currentState = state.valueOrNull;
    if (currentState == null ||
        currentState.isLocked ||
        !currentState.showFeedback) {
      return;
    }

    state = AsyncValue.data(
      currentState.copyWith(
        currentIndex: currentState.currentIndex + 1,
        showFeedback: false,
        selectedAnswer: null,
        lastAnswerCorrect: false,
      ),
    );
  }

  Future<SessionFinishResult?> finishSession({bool isReplay = false}) async {
    final currentState = state.valueOrNull;
    if (currentState == null || currentState.session == null) return null;

    state = AsyncValue.data(currentState.copyWith(isLocked: true));

    try {
      final BattleOutcome outcome = resolveBattleOutcome(
        isBoss: currentState.isBoss,
        totalQuestions: currentState.session!.entries.length,
        correctCount: currentState.correctCount,
        hearts: currentState.hearts,
      );
      final bool shouldRewardXp = !isReplay && outcome.passed;
      final SessionFinishResult result = await ref
          .read(quizSessionRepositoryProvider)
          .finishSession(
            sessionId: currentState.session!.id,
            score: currentState.score,
            correctCount: currentState.correctCount,
            wrongCount: currentState.wrongCount,
            skippedCount: currentState.skippedCount,
            updateProfileScore: !isReplay,
            xpEarned: shouldRewardXp ? currentState.score : 0,
            coinsEarned: resolveBattleCoins(
              score: currentState.score,
              correctCount: currentState.correctCount,
              passed: outcome.passed,
              isBoss: currentState.isBoss,
              isReplay: isReplay,
            ),
          );

      return result;
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return null;
    }
  }

  Future<void> abandonSession() async {
    final currentState = state.valueOrNull;
    final String? sessionId = currentState?.session?.id;
    if (sessionId == null) {
      return;
    }
    await ref.read(quizSessionRepositoryProvider).abandonSession(sessionId);
  }
}
