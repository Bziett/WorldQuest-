import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:wordquest/core/theme/app_theme.dart';
import 'package:wordquest/features/speed_run/presentation/controllers/speed_run_controller.dart';
import 'package:wordquest/features/speed_run/presentation/controllers/speed_run_state.dart';
import 'package:wordquest/shared/data/profile_providers.dart';
import 'widgets/speed_run_sections.dart';
import 'wordquest_speed_run_result_screen.dart';

class WordQuestSpeedRunScreen extends ConsumerStatefulWidget {
  const WordQuestSpeedRunScreen({super.key});

  @override
  ConsumerState<WordQuestSpeedRunScreen> createState() =>
      _WordQuestSpeedRunScreenState();
}

class _WordQuestSpeedRunScreenState
    extends ConsumerState<WordQuestSpeedRunScreen> {
  bool _isLeaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(speedRunControllerProvider.notifier).startSpeedRun();
    });
  }

  Future<void> _onFinish(SpeedRunState state) async {
    final summary = await ref
        .read(speedRunControllerProvider.notifier)
        .finishSession();
    if (summary == null || !mounted) return;

    ref.read(profileControllerProvider.notifier).reload();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => WordQuestSpeedRunResultScreen(summary: summary),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final speedRunAsync = ref.watch(speedRunControllerProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final bg = colorScheme.surface;
    final bgSoft = colorScheme.surfaceContainerLow;
    final textPrimary = colorScheme.onSurface;
    final palette = context.palette;

    // Listen for auto-finish when time is up
    ref.listen(speedRunControllerProvider, (previous, next) {
      if (next.valueOrNull?.isFinishing == true &&
          previous?.valueOrNull?.isFinishing != true) {
        _onFinish(next.value!);
      }
    });

    return PopScope(
      canPop: _isLeaving,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || _isLeaving) {
          return;
        }
        await _confirmExit();
      },
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          elevation: 0,
          title: Text(
            'SPEED RUN',
            style: TextStyle(
              color: textPrimary,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
        ),
        body: speedRunAsync.when(
          data: (state) => _buildContent(state, bg: bg, bgSoft: bgSoft),
          loading: () =>
              Center(child: CircularProgressIndicator(color: palette.brand)),
          error: (error, _) => _buildError(error.toString()),
        ),
      ),
    );
  }

  Future<void> _confirmExit() async {
    final bool? shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Exit speed run?'),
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
      await ref.read(speedRunControllerProvider.notifier).abandonSession();
    } finally {
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  Widget _buildContent(
    SpeedRunState state, {
    required Color bg,
    required Color bgSoft,
  }) {
    if (state.session == null) return const SizedBox.shrink();

    final entry = state.currentEntry;
    if (entry == null) return const Center(child: Text('Session Ended'));

    final question = entry.question;
    final bool isTimeLow = state.secondsLeft <= 10;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [bg, bgSoft],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              SpeedRunTimerHeader(
                secondsLeft: state.secondsLeft,
                totalSeconds: state.totalSeconds,
                isTimeLow: isTimeLow,
              ),
              const SizedBox(height: 32),
              SpeedRunStatsRow(
                score: state.score,
                combo: state.combo,
                correctCount: state.correctCount,
                wrongCount: state.wrongCount,
                skippedCount: state.skippedCount,
              ),
              const SizedBox(height: 48),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SpeedRunQuestionDisplay(question: question),
                    const SizedBox(height: 48),
                    SpeedRunChoicesColumn(
                      question: question,
                      isLocked: state.isLocked,
                      onChoose: (choice) => ref
                          .read(speedRunControllerProvider.notifier)
                          .submitAnswer(choice),
                    ),
                  ],
                ),
              ),
              SpeedRunFooterSection(
                onSkip: () => ref
                    .read(speedRunControllerProvider.notifier)
                    .skipQuestion(),
                isLocked: state.isLocked,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError(String message) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: context.palette.danger, size: 48),
          const SizedBox(height: 16),
          Text(message, style: TextStyle(color: colorScheme.onSurfaceVariant)),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () =>
                ref.read(speedRunControllerProvider.notifier).startSpeedRun(),
            child: const Text('RETRY'),
          ),
        ],
      ),
    );
  }
}
