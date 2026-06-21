import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wordquest/features/battle/presentation/controllers/battle_rules.dart';
import 'package:wordquest/shared/data/map_providers.dart';
import 'package:wordquest/shared/data/quiz_providers.dart';
import 'package:wordquest/shared/models/quiz_models.dart';
import 'package:wordquest/shared/models/world_models.dart';
import 'speed_run_rules.dart';
import 'speed_run_state.dart';

final AutoDisposeAsyncNotifierProvider<SpeedRunController, SpeedRunState>
speedRunControllerProvider =
    AsyncNotifierProvider.autoDispose<SpeedRunController, SpeedRunState>(
      SpeedRunController.new,
    );

class SpeedRunController extends AutoDisposeAsyncNotifier<SpeedRunState> {
  Timer? _timer;

  @override
  FutureOr<SpeedRunState> build() {
    ref.onDispose(() {
      _timer?.cancel();
    });
    return const SpeedRunState();
  }

  Future<void> startSpeedRun() async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      await ref.read(speedRunRepositoryProvider).ensureCanStartRun();

      final _SpeedRunProgressTarget target = await _resolveProgressTarget();
      final questions = await _fetchProgressQuestions(target);

      if (questions.isEmpty) {
        throw Exception('Chua co cau hoi Speed Run cho tien trinh hien tai.');
      }

      // Shuffle both questions and choices for variety
      questions.shuffle();
      final shuffledQuestions = questions
          .map((question) => question.copyWithShuffledChoices())
          .toList();

      final session = await ref
          .read(quizSessionRepositoryProvider)
          .startSession(
            mode: QuizMode.speed,
            worldId: target.world.id,
            nodeId: target.node.id,
            questions: shuffledQuestions,
          );

      final int payloadSeconds = shuffledQuestions
          .map((question) => question.timeLimitSeconds)
          .whereType<int>()
          .fold<int>(0, (sum, value) => sum + value);
      final int totalSeconds = payloadSeconds > 0 ? payloadSeconds : 60;

      _startTimer();

      return SpeedRunState(
        session: session,
        secondsLeft: totalSeconds,
        totalSeconds: totalSeconds,
      );
    });
  }

  Future<_SpeedRunProgressTarget> _resolveProgressTarget() async {
    final WorldMapSnapshot snapshot = await ref
        .read(worldMapRepositoryProvider)
        .loadWorldMap();
    if (snapshot.worlds.isEmpty || snapshot.nodes.isEmpty) {
      throw StateError('No active world map configured.');
    }

    final Map<String, WorldProgression> progressionByWorld =
        <String, WorldProgression>{
          for (final WorldProgression item in snapshot.progressions)
            item.worldId: item,
        };

    World world = snapshot.worlds.first;
    for (final World candidate in snapshot.worlds) {
      if (progressionByWorld[candidate.id]?.worldState == WorldState.active) {
        world = candidate;
        break;
      }
    }

    final List<WorldNode> nodes =
        snapshot.nodes
            .where(
              (node) =>
                  node.worldId == world.id &&
                  node.unlockLevel <= snapshot.profileLevel,
            )
            .toList()
          ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

    if (nodes.isEmpty) {
      throw StateError('No unlocked nodes for current progress.');
    }

    final WorldProgression? progression = progressionByWorld[world.id];
    final String? lastNodeId = progression?.lastNodeId;
    WorldNode node = nodes.first;
    if (lastNodeId != null) {
      final int lastIndex = nodes.indexWhere((item) => item.id == lastNodeId);
      if (lastIndex >= 0 && lastIndex < nodes.length - 1) {
        node = nodes[lastIndex + 1];
      } else if (lastIndex >= 0) {
        node = nodes[lastIndex];
      }
    }

    return _SpeedRunProgressTarget(
      world: world,
      node: node,
      setup: resolveBattleSetup(world: world, node: node),
    );
  }

  Future<List<QuizQuestion>> _fetchProgressQuestions(
    _SpeedRunProgressTarget target,
  ) async {
    final questionRepository = ref.read(questionRepositoryProvider);

    final List<QuizQuestion> speedQuestions = await questionRepository
        .fetchQuestions(
          mode: QuizMode.speed,
          worldId: target.world.id,
          categoryCode: target.setup.categoryCode,
          difficultyId: target.setup.difficultyId,
          limit: 10,
        );
    if (speedQuestions.isNotEmpty) {
      return speedQuestions;
    }

    final List<QuizQuestion> battleQuestions = await questionRepository
        .fetchQuestions(
          mode: target.setup.isBoss ? QuizMode.boss : QuizMode.battle,
          worldId: target.world.id,
          categoryCode: target.setup.categoryCode,
          difficultyId: target.setup.difficultyId,
          limit: 10,
        );
    if (battleQuestions.isNotEmpty) {
      return battleQuestions;
    }

    return questionRepository.fetchQuestions(
      mode: QuizMode.speed,
      categoryCode: target.setup.categoryCode,
      difficultyId: target.setup.difficultyId,
      limit: 10,
    );
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final currentState = state.valueOrNull;
      if (currentState == null ||
          currentState.secondsLeft <= 0 ||
          currentState.isFinishing) {
        timer.cancel();
        if (currentState != null && currentState.secondsLeft <= 0) {
          // Auto finish if time is up
          // We can't call async from here easily, but we can update state
          state = AsyncValue.data(
            currentState.copyWith(secondsLeft: 0, isFinishing: true),
          );
        }
        return;
      }

      state = AsyncValue.data(
        currentState.copyWith(secondsLeft: currentState.secondsLeft - 1),
      );
    });
  }

  Future<void> submitAnswer(String choice) async {
    final currentState = state.valueOrNull;
    if (currentState == null ||
        currentState.isLocked ||
        currentState.isFinishing) {
      return;
    }

    final entry = currentState.currentEntry;
    if (entry == null) return;

    final isCorrect =
        normalizeAnswer(choice) == normalizeAnswer(entry.question.answer);
    final SpeedRunScoreUpdate scoreUpdate = resolveSpeedRunScore(
      isCorrect: isCorrect,
      currentScore: currentState.score,
      currentCombo: currentState.combo,
      currentCorrect: currentState.correctCount,
      currentWrong: currentState.wrongCount,
    );

    state = AsyncValue.data(currentState.copyWith(isLocked: true));

    try {
      await ref
          .read(quizSessionRepositoryProvider)
          .recordAnswer(
            entry: entry,
            rawAnswer: choice,
            isCorrect: isCorrect,
            scoreDelta: scoreUpdate.scoreDelta,
          );

      final isLast = currentState.isLastQuestion;

      state = AsyncValue.data(
        state.value!.copyWith(
          isLocked: false,
          score: scoreUpdate.score,
          combo: scoreUpdate.combo,
          correctCount: scoreUpdate.correctCount,
          wrongCount: scoreUpdate.wrongCount,
          currentIndex: isLast
              ? currentState.currentIndex
              : currentState.currentIndex + 1,
          isFinishing: isLast,
        ),
      );
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> skipQuestion() async {
    final currentState = state.valueOrNull;
    if (currentState == null ||
        currentState.isLocked ||
        currentState.isFinishing) {
      return;
    }

    final entry = currentState.currentEntry;
    if (entry == null) return;

    state = AsyncValue.data(currentState.copyWith(isLocked: true));

    try {
      await ref
          .read(quizSessionRepositoryProvider)
          .recordAnswer(
            entry: entry,
            rawAnswer: '',
            isCorrect: false,
            scoreDelta: 0,
            isSkipped: true,
          );

      final isLast = currentState.isLastQuestion;

      state = AsyncValue.data(
        state.value!.copyWith(
          isLocked: false,
          combo: 0,
          skippedCount: currentState.skippedCount + 1,
          currentIndex: isLast
              ? currentState.currentIndex
              : currentState.currentIndex + 1,
          isFinishing: isLast,
        ),
      );
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<SpeedRunSummary?> finishSession() async {
    final currentState = state.valueOrNull;
    if (currentState == null || currentState.session == null) return null;

    _timer?.cancel();
    state = AsyncValue.data(
      currentState.copyWith(isLocked: true, isFinishing: true),
    );

    try {
      final SessionFinishResult finishResult = await ref
          .read(quizSessionRepositoryProvider)
          .finishSession(
            sessionId: currentState.session!.id,
            score: currentState.score,
            correctCount: currentState.correctCount,
            wrongCount: currentState.wrongCount,
            skippedCount: currentState.skippedCount,
          );

      final int gems = resolveSpeedRunGems(currentState.score);
      final summary = await ref
          .read(speedRunRepositoryProvider)
          .recordResult(
            score: currentState.score,
            xpEarned: finishResult.xpEarned,
            gems: gems,
            correctCount: currentState.correctCount,
            wrongCount: currentState.wrongCount,
            skippedCount: currentState.skippedCount,
            levelReward: finishResult.levelReward,
          );

      return summary;
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return null;
    }
  }

  Future<void> abandonSession() async {
    final currentState = state.valueOrNull;
    final String? sessionId = currentState?.session?.id;
    _timer?.cancel();
    if (sessionId == null) {
      return;
    }
    await ref.read(quizSessionRepositoryProvider).abandonSession(sessionId);
  }
}

class _SpeedRunProgressTarget {
  const _SpeedRunProgressTarget({
    required this.world,
    required this.node,
    required this.setup,
  });

  final World world;
  final WorldNode node;
  final BattleSetup setup;
}
