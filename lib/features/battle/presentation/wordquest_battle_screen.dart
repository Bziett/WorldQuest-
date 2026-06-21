import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:wordquest/core/theme/app_theme.dart';
import 'package:wordquest/features/battle/presentation/controllers/battle_controller.dart';
import 'package:wordquest/features/battle/presentation/controllers/battle_rules.dart';
import 'package:wordquest/features/battle/presentation/controllers/battle_state.dart';
import 'package:wordquest/shared/models/world_models.dart';
import 'widgets/battle_sections.dart';
import 'wordquest_battle_result_screen.dart';

class WordQuestBattleScreen extends ConsumerStatefulWidget {
  const WordQuestBattleScreen({
    super.key,
    required this.world,
    required this.node,
    this.nextWorldId,
    this.isReplay = false,
  });

  final World world;
  final WorldNode node;
  final String? nextWorldId;
  final bool isReplay;

  @override
  ConsumerState<WordQuestBattleScreen> createState() =>
      _WordQuestBattleScreenState();
}

class _WordQuestBattleScreenState extends ConsumerState<WordQuestBattleScreen> {
  bool _isLeaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBattle();
    });
  }

  void _loadBattle() {
    ref
        .read(battleControllerProvider.notifier)
        .startBattle(world: widget.world, node: widget.node);
  }

  Future<void> _onFinish(BattleState state) async {
    final session = state.session;
    if (session == null) {
      return;
    }

    final bool isBoss = widget.node.nodeType == NodeType.boss;
    final int total = session.entries.length;
    final BattleOutcome outcome = resolveBattleOutcome(
      isBoss: isBoss,
      totalQuestions: total,
      correctCount: state.correctCount,
      hearts: state.hearts,
    );

    final result = await ref
        .read(battleControllerProvider.notifier)
        .finishSession(isReplay: widget.isReplay);

    if (result == null || !mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => WordQuestBattleResultScreen(
          world: widget.world,
          node: widget.node,
          score: state.score,
          correctCount: state.correctCount,
          totalQuestions: total,
          isBoss: isBoss,
          passed: outcome.passed,
          isReplay: widget.isReplay,
          finishResult: result,
          rank: outcome.rank,
          nextWorldId: widget.nextWorldId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final battleAsync = ref.watch(battleControllerProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.palette;

    return PopScope(
      canPop: _isLeaving,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || _isLeaving) {
          return;
        }
        await _confirmExit();
      },
      child: Scaffold(
        backgroundColor: palette.background,
        appBar: AppBar(
          backgroundColor: palette.background,
          title: Text(
            widget.node.nodeType == NodeType.boss
                ? 'BOSS CHALLENGE'
                : 'BATTLE QUIZ',
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
              fontSize: 16,
            ),
          ),
        ),
        body: battleAsync.when(
          data: (state) => _buildContent(state),
          loading: () => Center(
            child: CircularProgressIndicator(color: colorScheme.primary),
          ),
          error: (error, _) => _buildError(error.toString()),
        ),
      ),
    );
  }

  Future<void> _confirmExit() async {
    final bool? shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Exit battle?'),
        content: const Text(
          'Your current run will be discarded and no progress will be saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Stay'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Exit'),
          ),
        ],
      ),
    );

    if (shouldExit != true || !mounted) {
      return;
    }

    setState(() {
      _isLeaving = true;
    });

    try {
      await ref.read(battleControllerProvider.notifier).abandonSession();
    } finally {
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  Widget _buildContent(BattleState state) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    if (state.session == null) {
      return const Center(child: Text('Loading session...'));
    }

    final entry = state.currentEntry;
    if (entry == null) {
      return const Center(child: Text('Session Error'));
    }

    final question = entry.question;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colorScheme.surfaceContainerLow, palette.background],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BattleHeaderSection(
                worldName: widget.world.name,
                currentIndex: state.currentIndex + 1,
                totalQuestions: state.session!.entries.length,
                isBoss: state.isBoss,
                hearts: state.hearts,
                combo: state.combo,
              ),
              const SizedBox(height: 24),
              BattleProgressSection(
                progress: state.currentIndex / state.session!.entries.length,
              ),
              const SizedBox(height: 32),
              BattleQuestionCard(question: question),
              const SizedBox(height: 32),
              Expanded(
                child: BattleChoicesList(
                  question: question,
                  state: state,
                  onChoiceSelected: (choice) {
                    ref
                        .read(battleControllerProvider.notifier)
                        .submitAnswer(choice);
                  },
                ),
              ),
              BattleFooterSection(
                state: state,
                onAdvance: () {
                  ref.read(battleControllerProvider.notifier).advance();
                },
                onFinish: () {
                  _onFinish(state);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError(String message) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: palette.danger, size: 64),
            const SizedBox(height: 16),
            Text(
              'Opps! Something went wrong.',
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _loadBattle, child: const Text('RETRY')),
          ],
        ),
      ),
    );
  }
}
