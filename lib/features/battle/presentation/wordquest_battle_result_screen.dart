import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:wordquest/core/theme/app_theme.dart';
import 'package:wordquest/core/utils/app_feedback.dart';
import 'package:wordquest/shared/models/quiz_models.dart';
import 'package:wordquest/shared/data/map_providers.dart';
import 'package:wordquest/shared/data/profile_providers.dart';
import 'package:wordquest/shared/models/world_models.dart';

class WordQuestBattleResultScreen extends ConsumerStatefulWidget {
  const WordQuestBattleResultScreen({
    super.key,
    required this.world,
    required this.node,
    required this.score,
    required this.correctCount,
    required this.totalQuestions,
    required this.isBoss,
    required this.passed,
    required this.isReplay,
    required this.finishResult,
    this.rank,
    this.nextWorldId,
  });

  final World world;
  final WorldNode node;
  final int score;
  final int correctCount;
  final int totalQuestions;
  final bool isBoss;
  final bool passed;
  final bool isReplay;
  final SessionFinishResult? finishResult;
  final String? rank;
  final String? nextWorldId;

  @override
  ConsumerState<WordQuestBattleResultScreen> createState() =>
      _WordQuestBattleResultScreenState();
}

class _WordQuestBattleResultScreenState
    extends ConsumerState<WordQuestBattleResultScreen> {
  bool _isSubmitting = false;
  bool _didSave = false;

  @override
  void initState() {
    super.initState();
    if (!widget.isReplay) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(profileControllerProvider.notifier).reload();
        _showLevelRewardIfNeeded();
      });
    }
    if (widget.passed && !widget.isReplay) {
      _saveProgressionIfNeeded();
    }
  }

  void _showLevelRewardIfNeeded() {
    final LevelReward? reward = widget.finishResult?.levelReward;
    if (!mounted || reward == null || !reward.didLevelUp) {
      return;
    }
    AppFeedback.showNotice(
      context,
      'Level ${reward.newLevel}! +${reward.bonusCoins} coins, +${reward.bonusGems} gems',
      duration: const Duration(milliseconds: 2600),
    );
  }

  Future<void> _saveProgressionIfNeeded() async {
    if (widget.isReplay || _isSubmitting || _didSave || !widget.passed) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await ref
          .read(worldMapControllerProvider.notifier)
          .completeNode(
            worldId: widget.world.id,
            nodeId: widget.node.id,
            isBoss: widget.isBoss,
            nextWorldId: widget.isBoss ? widget.nextWorldId : null,
          );

      ref.read(profileControllerProvider.notifier).reload();
      _didSave = true;
    } catch (error) {
      if (!mounted) return;
      AppFeedback.showNotice(context, 'Failed to save progress: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _exitResult() async {
    if (widget.isReplay) {
      Navigator.pop(context);
      return;
    }

    if (!_didSave && widget.passed) {
      await _saveProgressionIfNeeded();
    }

    if (!mounted) return;
    Navigator.pop(
      context,
      NodeCompletion(
        worldId: widget.world.id,
        nodeId: widget.node.id,
        passed: widget.passed,
        isBoss: widget.isBoss,
        nextWorldId: widget.nextWorldId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    final statusColor = widget.passed ? palette.success : palette.danger;
    final statusIcon = widget.passed
        ? Icons.emoji_events
        : Icons.sentiment_very_dissatisfied;
    final statusText = widget.passed ? 'VICTORY' : 'DEFEAT';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _exitResult();
      },
      child: Scaffold(
        backgroundColor: colorScheme.surface,
        body: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topCenter,
              radius: 1.2,
              colors: [
                statusColor.withValues(alpha: 0.15),
                colorScheme.surface,
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
              child: Column(
                children: [
                  Icon(statusIcon, color: statusColor, size: 80)
                      .animate()
                      .scale(duration: 600.ms, curve: Curves.elasticOut)
                      .shimmer(delay: 800.ms),
                  const SizedBox(height: 16),
                  Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                    ),
                  ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
                  const SizedBox(height: 8),
                  Text(
                    widget.world.name.toUpperCase(),
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                    ),
                  ).animate().fadeIn(delay: 400.ms),
                  const SizedBox(height: 48),
                  _buildResultsCard(),
                  const Spacer(),
                  _buildActionButton(),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: _isSubmitting ? null : _exitResult,
                    child: Text(
                      'BACK TO EXPEDITION',
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.7,
                        ),
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ).animate().fadeIn(delay: 1.seconds),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultsCard() {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    final SessionFinishResult? finishResult = widget.finishResult;
    final LevelReward? levelReward = finishResult?.levelReward;
    final int xpEarned = finishResult?.xpEarned ?? 0;
    final int coinsEarned = finishResult?.coinsEarned ?? 0;
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          _buildStatRow(
            'QUICKNESS',
            '${widget.correctCount}/${widget.totalQuestions}',
            Icons.timer_outlined,
          ),
          Divider(height: 32, color: colorScheme.outlineVariant),
          _buildStatRow(
            'ACCURACY',
            '${(widget.correctCount / widget.totalQuestions * 100).toInt()}%',
            Icons.track_changes,
          ),
          Divider(height: 32, color: colorScheme.outlineVariant),
          _buildStatRow(
            'XP EARNED',
            '+$xpEarned',
            Icons.bolt,
            valueColor: palette.success,
          ),
          Divider(height: 32, color: colorScheme.outlineVariant),
          _buildStatRow(
            'COINS EARNED',
            '+$coinsEarned',
            Icons.monetization_on_outlined,
            valueColor: palette.warning,
          ),
          if (levelReward != null && levelReward.didLevelUp) ...[
            Divider(height: 32, color: colorScheme.outlineVariant),
            _buildStatRow(
              'LEVEL UP',
              'Lv ${levelReward.newLevel}',
              Icons.stacked_line_chart,
              valueColor: palette.success,
            ),
            Divider(height: 32, color: colorScheme.outlineVariant),
            _buildStatRow(
              'LEVEL BONUS',
              '+${levelReward.bonusCoins} coins, +${levelReward.bonusGems} gems',
              Icons.card_giftcard_outlined,
              valueColor: palette.warning,
            ),
          ],
          if (widget.rank != null) ...[
            Divider(height: 32, color: colorScheme.outlineVariant),
            _buildStatRow(
              'GRADE',
              widget.rank!,
              Icons.star_outline,
              valueColor: palette.warning,
            ),
          ],
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildStatRow(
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

  Widget _buildActionButton() {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    return FilledButton(
      onPressed: _isSubmitting ? null : _exitResult,
      style: FilledButton.styleFrom(
        minimumSize: const Size(double.infinity, 64),
        backgroundColor: widget.passed
            ? palette.brand
            : colorScheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      child: _isSubmitting
          ? CircularProgressIndicator(color: colorScheme.onPrimary)
          : Text(
              widget.passed ? 'CONTINUE QUEST' : 'TRY AGAIN',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
    ).animate().fadeIn(delay: 800.ms).scale(begin: const Offset(0.9, 0.9));
  }
}
