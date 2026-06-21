import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:wordquest/core/services/supabase_service.dart';
import 'package:wordquest/shared/models/profile_models.dart';

class ProfileRepository {
  const ProfileRepository();

  Future<ProfileSnapshot> fetchSnapshot({int sessionLimit = 30}) async {
    final SupabaseClient? client = SupabaseService.client;
    if (client == null) {
      throw StateError('Supabase is not configured.');
    }

    final User? user = client.auth.currentUser;
    if (user == null) {
      throw StateError('No signed-in user.');
    }

    final Map<String, dynamic> profileRow = await client
        .from('profiles')
        .select(
          'id, display_name, level, xp_total, streak_days, total_score, coins, gems',
        )
        .eq('id', user.id)
        .single();

    final ProfileSummary profile = ProfileSummary.fromJson(profileRow);

    final List<dynamic> sessionRows = await client
        .from('game_sessions')
        .select(
          'id, mode, score, correct_count, wrong_count, skipped_count, ended_at, started_at',
        )
        .eq('profile_id', user.id)
        .eq('status', 'completed')
        .order('started_at', ascending: false)
        .limit(sessionLimit);

    final List<SessionSummary> sessions = sessionRows
        .map((row) => row as Map<String, dynamic>)
        .map((row) {
          return SessionSummary(
            id: row['id'] as String? ?? '',
            mode: row['mode'] as String? ?? '',
            score: _toInt(row['score']),
            correctCount: _toInt(row['correct_count']),
            wrongCount: _toInt(row['wrong_count']),
            skippedCount: _toInt(row['skipped_count']),
            endedAt: _parseDate(row['ended_at']),
          );
        })
        .where((session) => session.id.isNotEmpty)
        .toList();

    return ProfileSnapshot(profile: profile, sessions: sessions);
  }

  DateTime? _parseDate(dynamic value) {
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value)?.toLocal();
    }
    return null;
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
