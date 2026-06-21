import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:wordquest/core/services/supabase_service.dart';
import 'package:wordquest/shared/models/quiz_models.dart';

class SpeedRunRepository {
  const SpeedRunRepository();

  static const int maxDailyAttempts = 3;

  Future<int> fetchTodayAttempts() async {
    final SupabaseClient? client = SupabaseService.client;
    if (client == null) {
      throw StateError('Supabase is not configured.');
    }

    final User? user = client.auth.currentUser;
    if (user == null) {
      throw StateError('No signed-in user.');
    }

    final List<dynamic> rows = await client
        .from('daily_speedrun')
        .select('attempts_count')
        .eq('profile_id', user.id)
        .eq('date_key', _dateKey(DateTime.now()))
        .limit(1);

    if (rows.isEmpty) {
      return 0;
    }

    return _toInt((rows.first as Map<String, dynamic>)['attempts_count']);
  }

  Future<void> ensureCanStartRun() async {
    final int attempts = await fetchTodayAttempts();
    if (attempts >= maxDailyAttempts) {
      throw StateError('Daily Speedrun limit reached. Try again tomorrow.');
    }
  }

  Future<SpeedRunSummary> recordResult({
    required int score,
    required int xpEarned,
    required int gems,
    required int correctCount,
    required int wrongCount,
    required int skippedCount,
    required LevelReward levelReward,
  }) async {
    final SupabaseClient? client = SupabaseService.client;
    if (client == null) {
      throw StateError('Supabase is not configured.');
    }

    final User? user = client.auth.currentUser;
    if (user == null) {
      throw StateError('No signed-in user.');
    }

    final String dateKey = _dateKey(DateTime.now());
    final List<dynamic> rows = await client
        .from('daily_speedrun')
        .select('best_score, gems_earned, attempts_count')
        .eq('profile_id', user.id)
        .eq('date_key', dateKey)
        .limit(1);

    final int? existingBest = rows.isNotEmpty
        ? _toInt((rows.first as Map<String, dynamic>)['best_score'])
        : null;
    final int existingGems = rows.isNotEmpty
        ? _toInt((rows.first as Map<String, dynamic>)['gems_earned'])
        : 0;
    final int existingAttempts = rows.isNotEmpty
        ? _toInt((rows.first as Map<String, dynamic>)['attempts_count'])
        : 0;
    final int attemptsUsed = (existingAttempts + 1).clamp(0, maxDailyAttempts);

    final bool isNewBest = existingBest == null || score > existingBest;
    final int bestScore = isNewBest ? score : existingBest;

    if (existingBest == null) {
      await client.from('daily_speedrun').insert(<String, dynamic>{
        'profile_id': user.id,
        'date_key': dateKey,
        'best_score': score,
        'gems_earned': gems,
        'attempts_count': attemptsUsed,
      });
    } else {
      await client
          .from('daily_speedrun')
          .update(<String, dynamic>{
            'best_score': bestScore,
            'gems_earned': existingGems + gems,
            'attempts_count': attemptsUsed,
          })
          .eq('profile_id', user.id)
          .eq('date_key', dateKey);
    }

    if (gems > 0) {
      final Map<String, dynamic> profileRow = await client
          .from('profiles')
          .select('gems')
          .eq('id', user.id)
          .single();

      await client
          .from('profiles')
          .update(<String, dynamic>{'gems': _toInt(profileRow['gems']) + gems})
          .eq('id', user.id);
    }

    return SpeedRunSummary(
      dateKey: dateKey,
      bestScore: bestScore,
      runScore: score,
      xpEarned: xpEarned,
      runGems: gems,
      correctCount: correctCount,
      wrongCount: wrongCount,
      skippedCount: skippedCount,
      attemptsUsed: attemptsUsed,
      attemptsRemaining: (maxDailyAttempts - attemptsUsed).clamp(
        0,
        maxDailyAttempts,
      ),
      isNewBest: isNewBest,
      levelReward: levelReward,
    );
  }

  String _dateKey(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  int _toInt(dynamic value, {int fallback = 0}) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }
}
