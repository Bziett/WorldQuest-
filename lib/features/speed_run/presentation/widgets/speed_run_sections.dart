import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:wordquest/core/theme/app_theme.dart';
import 'package:wordquest/shared/models/quiz_models.dart';

class SpeedRunTimerHeader extends StatelessWidget {
  const SpeedRunTimerHeader({
    super.key,
    required this.secondsLeft,
    required this.totalSeconds,
    required this.isTimeLow,
  });

  final int secondsLeft;
  final int totalSeconds;
  final bool isTimeLow;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    return Column(
      children: [
        Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 100,
                  height: 100,
                  child: CircularProgressIndicator(
                    value: totalSeconds <= 0 ? 0 : secondsLeft / totalSeconds,
                    strokeWidth: 8,
                    backgroundColor: colorScheme.outlineVariant,
                    color: isTimeLow ? palette.danger : palette.brand,
                  ),
                ),
                Text(
                  '$secondsLeft',
                  style: TextStyle(
                    color: isTimeLow ? palette.danger : colorScheme.onSurface,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            )
            .animate(target: isTimeLow ? 1 : 0)
            .scale(
              begin: const Offset(1, 1),
              end: const Offset(1.1, 1.1),
              curve: Curves.fastOutSlowIn,
            )
            .shake(duration: 500.ms, hz: 2),
        const SizedBox(height: 12),
        Text(
          'SECONDS REMAINING',
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }
}

class SpeedRunStatsRow extends StatelessWidget {
  const SpeedRunStatsRow({
    super.key,
    required this.score,
    required this.combo,
    required this.correctCount,
    required this.wrongCount,
    required this.skippedCount,
  });

  final int score;
  final int combo;
  final int correctCount;
  final int wrongCount;
  final int skippedCount;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildStatItem(context, 'SCORE', '$score', palette.brand),
        _buildStatItem(context, 'COMBO', 'X$combo', palette.success),
        _buildStatItem(context, 'RIGHT', '$correctCount', palette.success),
        _buildStatItem(
          context,
          'MISS',
          '${wrongCount + skippedCount}',
          palette.danger,
        ),
      ],
    ).animate();
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
          children: [
            Text(
              label,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        )
        .animate(key: ValueKey(value))
        .fadeIn()
        .scale(begin: const Offset(0.9, 0.9));
  }
}

class SpeedRunQuestionDisplay extends StatelessWidget {
  const SpeedRunQuestionDisplay({super.key, required this.question});

  final QuizQuestion question;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              question.clue,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
            if (question.hint != null) ...[
              const SizedBox(height: 12),
              Text(
                question.hint!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colorScheme.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        )
        .animate(key: ValueKey(question.id))
        .fadeIn(duration: 300.ms)
        .slideY(begin: 0.1, end: 0);
  }
}

class SpeedRunChoicesColumn extends StatelessWidget {
  const SpeedRunChoicesColumn({
    super.key,
    required this.question,
    required this.onChoose,
    required this.isLocked,
  });

  final QuizQuestion question;
  final ValueChanged<String> onChoose;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    return Column(
      children: question.choices.map((choice) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: isLocked ? null : () => onChoose(choice),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: colorScheme.outlineVariant,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: palette.shadow.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  choice,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ).animate().fadeIn(delay: 100.ms).slideX(begin: 0.05, end: 0);
      }).toList(),
    );
  }
}

class SpeedRunFooterSection extends StatelessWidget {
  const SpeedRunFooterSection({
    super.key,
    required this.onSkip,
    required this.isLocked,
  });

  final VoidCallback onSkip;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: isLocked ? null : onSkip,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 56),
              foregroundColor: colorScheme.onSurfaceVariant,
              side: BorderSide(color: colorScheme.outlineVariant),
              backgroundColor: colorScheme.surface,
            ),
            child: const Text(
              'SKIP QUESTION',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ],
    );
  }
}
