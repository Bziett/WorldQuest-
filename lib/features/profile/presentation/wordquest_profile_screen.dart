import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:wordquest/core/theme/app_theme.dart';
import 'package:wordquest/features/profile/presentation/wordquest_account_settings_screen.dart';
import 'package:wordquest/features/profile/presentation/wordquest_inventory_screen.dart';
import 'package:wordquest/shared/data/profile_providers.dart';
import 'package:wordquest/shared/models/profile_models.dart';
import 'package:wordquest/shared/models/quiz_models.dart';

class WordQuestProfileScreen extends ConsumerWidget {
  const WordQuestProfileScreen({super.key});

  static const List<String> _weekdayLabels = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileControllerProvider);
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        elevation: 0,
        title: const Text('Profile'),
        titleTextStyle: TextStyle(
          color: palette.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            color: palette.textPrimary,
            onPressed: () =>
                ref.read(profileControllerProvider.notifier).reload(),
          ),
        ],
      ),
      body: profileAsync.when(
        data: (snapshot) => _buildContent(context, ref, snapshot),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            _buildErrorState(context, ref, error.toString()),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    ProfileSnapshot snapshot,
  ) {
    final ProfileSummary profile = snapshot.profile;
    final List<SessionSummary> sessions = snapshot.sessions;

    final int totalCorrect = sessions.fold<int>(
      0,
      (sum, item) => sum + item.correctCount,
    );
    final int totalAnswers = sessions.fold<int>(
      0,
      (sum, item) => sum + item.totalAnswers,
    );
    final double accuracy = totalAnswers == 0
        ? 0
        : (totalCorrect / totalAnswers) * 100.0;

    final LevelProgress level = resolveLevelProgress(profile.xpTotal);
    final List<int> weeklyScores = _buildWeeklyScoreBars(sessions);
    final int weekBest = weeklyScores.fold<int>(0, (a, b) => a > b ? a : b);
    final palette = context.palette;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeroCard(
            context: context,
            profile: profile,
            level: level,
            onEditAccount: () => _openAccountSettings(context, ref, profile),
          ),
          const SizedBox(height: 16),
          _buildWalletRow(context, profile),
          const SizedBox(height: 16),
          _buildTopStatsRow(context, profile),
          const SizedBox(height: 20),
          _buildSpeedrunCard(
            context: context,
            scores: weeklyScores,
            weekBest: weekBest,
          ),
          const SizedBox(height: 20),
          Text(
            'Recent sessions',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: palette.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          if (sessions.isEmpty)
            _buildEmptyRecentCard(context)
          else
            _buildRecentSessionsCard(context, sessions),
          const SizedBox(height: 16),
          _buildInventoryButton(context),
          const SizedBox(height: 8),
          _buildAccountSettingsButton(context, ref, profile),
          const SizedBox(height: 8),
          Text(
            'Overall accuracy: ${accuracy.toStringAsFixed(0)}%',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: palette.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard({
    required BuildContext context,
    required ProfileSummary profile,
    required LevelProgress level,
    required VoidCallback onEditAccount,
  }) {
    final String initial = profile.displayName.trim().isEmpty
        ? 'P'
        : profile.displayName.trim().substring(0, 1).toUpperCase();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF615FFF),
            Color(0xFF8E51FF),
            Color(0xFFE12AFB),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x996366F6),
            blurRadius: 28,
            offset: Offset(0, 12),
            spreadRadius: -12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Silver III',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.82),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: Colors.white,
                    size: 18,
                  ),
                  onPressed: onEditAccount,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              SizedBox(
                width: 90,
                height: 90,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: 1,
                      strokeWidth: 7,
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                    CircularProgressIndicator(
                      value: level.progress,
                      strokeWidth: 7,
                      color: Colors.white,
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Lv ${profile.level}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${(level.progress * 100).round()}%',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'XP to next level',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.82),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: _formatInt(level.currentLevelXp),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextSpan(
                            text: ' / ${_formatInt(xpPerLevel)}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.72),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        minHeight: 8,
                        value: level.progress,
                        backgroundColor: Colors.white.withValues(alpha: 0.25),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_formatInt(level.xpRemaining)} XP to Lv ${level.level + 1}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.82),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTopStatsRow(BuildContext context, ProfileSummary profile) {
    return Row(
      children: [
        Expanded(
          child: _buildQuickStatCard(
            context: context,
            label: 'Streak',
            value: '${profile.streakDays}d',
            color: const Color(0xFFF59E0B),
            icon: Icons.local_fire_department_outlined,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildQuickStatCard(
            context: context,
            label: 'Score',
            value: _formatInt(profile.totalScore),
            color: const Color(0xFF6366F1),
            icon: Icons.emoji_events_outlined,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildQuickStatCard(
            context: context,
            label: 'Level',
            value: profile.level.toString(),
            color: const Color(0xFF10B981),
            icon: Icons.stacked_line_chart,
          ),
        ),
      ],
    );
  }

  Widget _buildWalletRow(BuildContext context, ProfileSummary profile) {
    return Row(
      children: [
        Expanded(
          child: _buildQuickStatCard(
            context: context,
            label: 'Coins',
            value: _formatInt(profile.coins),
            color: const Color(0xFFF59E0B),
            icon: Icons.monetization_on_outlined,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildQuickStatCard(
            context: context,
            label: 'Gems',
            value: _formatInt(profile.gems),
            color: const Color(0xFF8B5CF6),
            icon: Icons.diamond_outlined,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStatCard({
    required BuildContext context,
    required String label,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
        boxShadow: <BoxShadow>[
          BoxShadow(color: palette.shadow, blurRadius: 3, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(
              color: palette.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: palette.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpeedrunCard({
    required BuildContext context,
    required List<int> scores,
    required int weekBest,
  }) {
    final int maxScore = scores.fold<int>(1, (a, b) => a > b ? a : b);
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
        boxShadow: <BoxShadow>[
          BoxShadow(color: palette.shadow, blurRadius: 3, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Daily Speedrun',
                style: TextStyle(
                  color: palette.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Speedrun history is shown below.'),
                    ),
                  );
                },
                icon: const Icon(Icons.history, size: 16),
                label: const Text('History'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 128,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List<Widget>.generate(_weekdayLabels.length, (
                int index,
              ) {
                final int score = scores[index];
                final double ratio = (score / maxScore).clamp(0, 1);
                final bool isPeak = score == weekBest && weekBest > 0;
                final double barHeight = 20 + (78 * ratio);

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOut,
                        width: 28,
                        height: barHeight,
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                          ),
                          color: isPeak ? null : palette.brandSoft,
                          gradient: isPeak
                              ? const LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: <Color>[
                                    Color(0xFF615FFF),
                                    Color(0xFFA684FF),
                                  ],
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _weekdayLabels[index],
                        style: TextStyle(
                          color: palette.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: palette.border.withValues(alpha: 0.6)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Best this week',
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${_formatInt(weekBest)} pts',
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentSessionsCard(
    BuildContext context,
    List<SessionSummary> sessions,
  ) {
    final List<SessionSummary> recent = sessions.take(4).toList();
    final palette = context.palette;

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: List<Widget>.generate(recent.length, (int index) {
          final SessionSummary session = recent[index];
          return _buildRecentSessionRow(
            context: context,
            session: session,
            showDivider: index != recent.length - 1,
          );
        }),
      ),
    );
  }

  Widget _buildRecentSessionRow({
    required BuildContext context,
    required SessionSummary session,
    required bool showDivider,
  }) {
    final palette = context.palette;
    final int total = session.totalAnswers;
    final int sessionAccuracy = total == 0
        ? 0
        : ((session.correctCount / total) * 100).round();

    return Container(
      decoration: BoxDecoration(
        border: showDivider
            ? Border(
                bottom: BorderSide(
                  color: palette.border.withValues(alpha: 0.6),
                ),
              )
            : null,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: palette.brandSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _sessionIcon(session.mode),
              size: 20,
              color: palette.brand,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _sessionTitle(session.mode),
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_timeAgoLabel(session.endedAt)} · $sessionAccuracy% accuracy',
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '+${_formatInt(session.score)}',
                style: TextStyle(
                  color: palette.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'score',
                style: TextStyle(
                  color: palette.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right_rounded, color: palette.textSecondary),
        ],
      ),
    );
  }

  Widget _buildEmptyRecentCard(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Text(
        'Chua co session nao duoc luu.',
        style: TextStyle(
          color: palette.textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildAccountSettingsButton(
    BuildContext context,
    WidgetRef ref,
    ProfileSummary profile,
  ) {
    final palette = context.palette;
    return OutlinedButton.icon(
      onPressed: () {
        _openAccountSettings(context, ref, profile);
      },
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: BorderSide(color: palette.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: palette.surface,
      ),
      icon: Icon(Icons.settings_outlined, color: palette.textPrimary),
      label: Text(
        'Account settings',
        style: TextStyle(
          color: palette.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Future<void> _openAccountSettings(
    BuildContext context,
    WidgetRef ref,
    ProfileSummary profile,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WordQuestAccountSettingsScreen(profile: profile),
      ),
    );
    ref.read(profileControllerProvider.notifier).reload();
  }

  Widget _buildInventoryButton(BuildContext context) {
    final palette = context.palette;
    return OutlinedButton.icon(
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const WordQuestInventoryScreen(),
          ),
        );
      },
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: BorderSide(color: palette.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: palette.surface,
      ),
      icon: Icon(Icons.inventory_2_outlined, color: palette.textPrimary),
      label: Text(
        'Shop & inventory',
        style: TextStyle(
          color: palette.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  List<int> _buildWeeklyScoreBars(List<SessionSummary> sessions) {
    final List<int> scores = List<int>.filled(7, 0);
    final DateTime now = DateTime.now();
    final DateTime startOfRange = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(const Duration(days: 6));

    for (final SessionSummary session in sessions) {
      if (session.mode != 'speed') {
        continue;
      }
      final DateTime? endedAt = session.endedAt;
      if (endedAt == null) {
        continue;
      }
      final DateTime day = DateTime(endedAt.year, endedAt.month, endedAt.day);
      if (day.isBefore(startOfRange)) {
        continue;
      }
      final int index = day.weekday - 1;
      if (index < 0 || index > 6) {
        continue;
      }
      if (session.score > scores[index]) {
        scores[index] = session.score;
      }
    }

    return scores;
  }

  IconData _sessionIcon(String mode) {
    switch (mode) {
      case 'boss':
        return Icons.shield_outlined;
      case 'speed':
        return Icons.bolt_outlined;
      case 'battle':
        return Icons.sports_martial_arts_outlined;
      default:
        return Icons.quiz_outlined;
    }
  }

  String _sessionTitle(String mode) {
    switch (mode) {
      case 'boss':
        return 'Boss Challenge';
      case 'speed':
        return 'Daily Speedrun';
      case 'battle':
        return 'Battle Quiz';
      default:
        return 'Session';
    }
  }

  String _timeAgoLabel(DateTime? date) {
    if (date == null) {
      return 'Unknown';
    }
    final Duration diff = DateTime.now().difference(date);
    if (diff.inDays <= 0) {
      return 'Today';
    }
    if (diff.inDays == 1) {
      return 'Yesterday';
    }
    if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    }
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '$month/$day';
  }

  String _formatInt(int value) {
    final String text = value.toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < text.length; i += 1) {
      final int fromEnd = text.length - i;
      buffer.write(text[i]);
      if (fromEnd > 1 && fromEnd % 3 == 1) {
        buffer.write(',');
      }
    }
    return buffer.toString();
  }

  Widget _buildErrorState(BuildContext context, WidgetRef ref, String message) {
    final palette = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Khong tai duoc profile.',
              style: TextStyle(color: palette.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(color: palette.textSecondary, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () =>
                  ref.read(profileControllerProvider.notifier).reload(),
              child: const Text('Thu lai'),
            ),
          ],
        ),
      ),
    );
  }
}
