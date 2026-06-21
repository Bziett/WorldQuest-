import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:wordquest/core/theme/app_theme.dart';
import 'package:wordquest/features/battle/presentation/controllers/battle_state.dart';
import 'package:wordquest/shared/models/quiz_models.dart';

class BattleHeaderSection extends StatelessWidget {
  const BattleHeaderSection({
    super.key,
    required this.worldName,
    required this.currentIndex,
    required this.totalQuestions,
    required this.isBoss,
    required this.hearts,
    required this.combo,
  });

  final String worldName;
  final int currentIndex;
  final int totalQuestions;
  final bool isBoss;
  final int hearts;
  final int combo;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              worldName.toUpperCase(),
              style: TextStyle(
                color: colorScheme.primary,
                fontWeight: FontWeight.w800,
                fontSize: 12,
                letterSpacing: 1.5,
              ),
            ),
            Text(
              'Question $currentIndex/$totalQuestions',
              style: TextStyle(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ],
        ),
        if (isBoss)
          _BossHearts(hearts: hearts)
        else
          _ComboCounter(combo: combo),
      ],
    );
  }
}

class _BossHearts extends StatelessWidget {
  const _BossHearts({required this.hearts});

  final int hearts;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    return Row(
      children: List.generate(3, (index) {
        final bool active = index < hearts;
        return Icon(
              Icons.favorite,
              color: active
                  ? palette.danger
                  : colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
              size: 28,
            )
            .animate(target: active ? 1 : 0)
            .scale(
              begin: const Offset(0.8, 0.8),
              end: const Offset(1, 1),
              curve: Curves.elasticOut,
            )
            .shake(duration: 500.ms, hz: 4);
      }).animate(interval: 100.ms).fadeIn(),
    );
  }
}

class _ComboCounter extends StatelessWidget {
  const _ComboCounter({required this.combo});

  final int combo;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    if (combo < 1) {
      return const SizedBox.shrink();
    }

    return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: palette.success.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: palette.success.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bolt, color: palette.success, size: 16),
              const SizedBox(width: 4),
              Text(
                'COMBO X$combo',
                style: TextStyle(
                  color: palette.success,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        )
        .animate(key: ValueKey(combo))
        .shimmer(duration: 1.seconds)
        .scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1))
        .then()
        .scale(begin: const Offset(1.1, 1.1), end: const Offset(1, 1));
  }
}

class BattleProgressSection extends StatelessWidget {
  const BattleProgressSection({super.key, required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
          ),
        ).animate(target: progress).scaleX(begin: 0.9, end: 1),
      ],
    );
  }
}

class BattleQuestionCard extends StatelessWidget {
  const BattleQuestionCard({super.key, required this.question});

  final QuizQuestion question;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final IconData icon = _questionIcon(question);
    final String label = _questionLabel(question);
    return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Column(
            children: [
              Icon(icon, color: colorScheme.primary, size: 32),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (question.imageEmoji != null || question.imageUrl != null) ...[
                _QuestionVisual(question: question),
                const SizedBox(height: 16),
              ],
              Text(
                question.clue,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                ),
              ),
              if (question.hint != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        color: colorScheme.primary,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          question.hint!,
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (question.timeLimitSeconds != null) ...[
                const SizedBox(height: 10),
                Text(
                  '${question.timeLimitSeconds}s suggested',
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        )
        .animate(key: ValueKey(question.id))
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.1, end: 0);
  }

  IconData _questionIcon(QuizQuestion question) {
    if (question.isImageChoice) {
      return Icons.image_search_rounded;
    }
    if (question.isSynonymMatch) {
      return Icons.compare_arrows_rounded;
    }
    if (question.isAntonymMatch) {
      return Icons.swap_horiz_rounded;
    }
    if (question.isUnscramble) {
      return Icons.shuffle_rounded;
    }
    if (question.isFillBlank) {
      return Icons.edit_note_rounded;
    }
    return Icons.quiz_rounded;
  }

  String _questionLabel(QuizQuestion question) {
    if (question.isImageChoice) {
      return 'PICTURE WORD';
    }
    if (question.isSynonymMatch) {
      return 'SYNONYM MATCH';
    }
    if (question.isAntonymMatch) {
      return 'ANTONYM MATCH';
    }
    if (question.isUnscramble) {
      return 'UNSCRAMBLE';
    }
    if (question.isFillBlank) {
      return 'FILL THE BLANK';
    }
    if (question.isTopicQuiz) {
      return 'TOPIC QUIZ';
    }
    return 'MULTIPLE CHOICE';
  }
}

class _QuestionVisual extends StatelessWidget {
  const _QuestionVisual({required this.question});

  final QuizQuestion question;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final String? imageUrl = question.imageUrl;
    if (imageUrl != null) {
      return Container(
        width: double.infinity,
        height: 164,
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Image.network(
            imageUrl,
            semanticLabel: question.imageAlt ?? question.answer,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) {
                return child;
              }
              return const _ImageLoadingVisual();
            },
            errorBuilder: (context, error, stackTrace) =>
                _EmojiVisual(emoji: question.imageEmoji),
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      height: 164,
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: _EmojiVisual(emoji: question.imageEmoji),
    );
  }
}

class _ImageLoadingVisual extends StatelessWidget {
  const _ImageLoadingVisual();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: colorScheme.primary,
        ),
      ),
    );
  }
}

class _EmojiVisual extends StatelessWidget {
  const _EmojiVisual({required this.emoji});

  final String? emoji;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        emoji ?? '?',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 72, height: 1),
      ),
    );
  }
}

class BattleChoicesList extends StatelessWidget {
  const BattleChoicesList({
    super.key,
    required this.question,
    required this.state,
    required this.onChoiceSelected,
  });

  final QuizQuestion question;
  final BattleState state;
  final ValueChanged<String> onChoiceSelected;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: question.choices.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final String choice = question.choices[index];
        return _BattleChoiceButton(
          choice: choice,
          question: question,
          state: state,
          onTap: () => onChoiceSelected(choice),
        );
      },
    );
  }
}

class _BattleChoiceButton extends StatelessWidget {
  const _BattleChoiceButton({
    required this.choice,
    required this.question,
    required this.state,
    required this.onTap,
  });

  final String choice;
  final QuizQuestion question;
  final BattleState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    final bool isSelected = state.selectedAnswer == choice;
    final bool isCorrect =
        normalizeAnswer(choice) == normalizeAnswer(question.answer);
    final bool showFeedback = state.showFeedback;

    Color borderColor = colorScheme.outlineVariant;
    Color backgroundColor = colorScheme.surface;
    Color textColor = colorScheme.onSurface;
    Widget? trailing;

    if (showFeedback) {
      if (isCorrect) {
        borderColor = palette.success;
        backgroundColor = palette.success.withValues(alpha: 0.1);
        textColor = palette.success;
        trailing = Icon(Icons.check_circle, color: palette.success, size: 20);
      } else if (isSelected) {
        borderColor = palette.danger;
        backgroundColor = palette.danger.withValues(alpha: 0.1);
        textColor = palette.danger;
        trailing = Icon(Icons.cancel, color: palette.danger, size: 20);
      }
    }

    final List<Widget> trailingWidgets = trailing == null
        ? const <Widget>[]
        : <Widget>[trailing];

    return Material(
      color: Colors.transparent,
      child:
          InkWell(
                onTap: (state.isLocked || state.showFeedback) ? null : onTap,
                borderRadius: BorderRadius.circular(16),
                child: AnimatedContainer(
                  duration: 200.ms,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor, width: 2),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: borderColor.withValues(alpha: 0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          choice,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ...trailingWidgets,
                    ],
                  ),
                ),
              )
              .animate(target: isSelected && showFeedback && !isCorrect ? 1 : 0)
              .shake(hz: 8, duration: 400.ms)
              .animate(target: isCorrect && showFeedback ? 1 : 0)
              .scale(
                begin: const Offset(1, 1),
                end: const Offset(1.02, 1.02),
                duration: 200.ms,
              ),
    );
  }
}

class BattleFooterSection extends StatelessWidget {
  const BattleFooterSection({
    super.key,
    required this.state,
    required this.onAdvance,
    required this.onFinish,
  });

  final BattleState state;
  final VoidCallback onAdvance;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    return Column(
      children: [
        if (state.showFeedback)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: FilledButton(
              onPressed: state.isLocked
                  ? null
                  : () {
                      if (state.isFinishing) {
                        onFinish();
                      } else {
                        onAdvance();
                      }
                    },
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                backgroundColor: state.lastAnswerCorrect
                    ? palette.success
                    : palette.brand,
                foregroundColor: state.lastAnswerCorrect
                    ? Colors.black
                    : Colors.white,
              ),
              child: Text(
                state.isFinishing ? 'FINISH BATTLE' : 'NEXT QUESTION',
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9)),
          ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'SCORE: ${state.score}',
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
            if (state.isLocked)
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: palette.brand,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
