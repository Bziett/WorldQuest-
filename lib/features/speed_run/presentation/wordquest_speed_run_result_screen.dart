import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:wordquest/core/theme/app_theme.dart';
import 'package:wordquest/core/utils/app_feedback.dart';
import 'package:wordquest/shared/models/quiz_models.dart';

class WordQuestSpeedRunResultScreen extends StatefulWidget {
  const WordQuestSpeedRunResultScreen({super.key, required this.summary});

  final SpeedRunSummary summary;

  @override
  State<WordQuestSpeedRunResultScreen> createState() =>
      _WordQuestSpeedRunResultScreenState();
}

class _WordQuestSpeedRunResultScreenState
    extends State<WordQuestSpeedRunResultScreen> {
  SpeedRunSummary get summary => widget.summary;

  @override
  void initState() {
    super.initState();
    if (summary.levelReward.didLevelUp) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        AppFeedback.showNotice(
          context,
          'Level ${summary.levelReward.newLevel}! +${summary.levelReward.bonusCoins} coins, +${summary.levelReward.bonusGems} gems',
          duration: const Duration(milliseconds: 2600),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    final bg = colorScheme.surface;
    final bgSoft = colorScheme.surfaceContainerLow;

    return Scaffold(
      backgroundColor: bg,
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.2,
            colors: [palette.brand.withValues(alpha: 0.12), bgSoft],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
            child: Column(
              children: [
                Icon(Icons.flash_on, color: palette.brand, size: 80)
                    .animate()
                    .scale(duration: 600.ms, curve: Curves.elasticOut)
                    .shimmer(delay: 800.ms),
                const SizedBox(height: 16),
                Text(
                  'RUN COMPLETE',
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
                if (summary.isNewBest)
                  Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: palette.successSoft,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: palette.success.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          'NEW PERSONAL BEST!',
                          style: TextStyle(
                            color: palette.success,
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                          ),
                        ),
                      )
                      .animate()
                      .fadeIn(delay: 400.ms)
                      .scale()
                      .shimmer(delay: 1.seconds)
                else
                  const SizedBox(height: 28),
                const SizedBox(height: 48),
                _buildSummaryCard(context),
                const Spacer(),
                FilledButton(
                      onPressed: () => Navigator.pop(context),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(double.infinity, 64),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text(
                        'BACK TO HUB',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
                    )
                    .animate()
                    .fadeIn(delay: 800.ms)
                    .scale(begin: const Offset(0.9, 0.9)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: palette.shadow.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildStatRow(
            context,
            'FINAL SCORE',
            '${summary.runScore}',
            Icons.emoji_events,
            valueColor: palette.brand,
          ),
          Divider(height: 32, color: colorScheme.outlineVariant),
          _buildStatRow(
            context,
            'GEMS EARNED',
            '+${summary.runGems}',
            Icons.diamond_outlined,
            valueColor: Colors.purpleAccent,
          ),
          Divider(height: 32, color: colorScheme.outlineVariant),
          _buildStatRow(
            context,
            'XP EARNED',
            '+${summary.xpEarned}',
            Icons.bolt_outlined,
            valueColor: palette.success,
          ),
          Divider(height: 32, color: colorScheme.outlineVariant),
          _buildStatRow(
            context,
            'ACCURACY',
            '${summary.correctCount}/${summary.correctCount + summary.wrongCount + summary.skippedCount}',
            Icons.track_changes,
          ),
          Divider(height: 32, color: colorScheme.outlineVariant),
          _buildStatRow(
            context,
            'TODAY\'S BEST',
            '${summary.bestScore}',
            Icons.history,
          ),
          Divider(height: 32, color: colorScheme.outlineVariant),
          _buildStatRow(
            context,
            'RUNS LEFT TODAY',
            '${summary.attemptsRemaining}',
            Icons.repeat_rounded,
          ),
          if (summary.levelReward.didLevelUp) ...[
            Divider(height: 32, color: colorScheme.outlineVariant),
            _buildStatRow(
              context,
              'LEVEL UP',
              'Lv ${summary.levelReward.newLevel}',
              Icons.stacked_line_chart,
              valueColor: palette.success,
            ),
            Divider(height: 32, color: colorScheme.outlineVariant),
            _buildStatRow(
              context,
              'LEVEL BONUS',
              '+${summary.levelReward.bonusCoins} coins, +${summary.levelReward.bonusGems} gems',
              Icons.card_giftcard_outlined,
              valueColor: palette.warning,
            ),
          ],
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildStatRow(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    Color? valueColor,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, color: colorScheme.onSurfaceVariant, size: 20),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: valueColor ?? colorScheme.onSurface,
              fontWeight: FontWeight.w900,
              fontSize: 20,
            ),
          ),
        ),
      ],
    );
  }
}
