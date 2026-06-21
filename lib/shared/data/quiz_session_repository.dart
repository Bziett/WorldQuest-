import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:wordquest/core/services/supabase_service.dart';
import 'package:wordquest/shared/models/quiz_models.dart';

class QuizSessionRepository {
  const QuizSessionRepository();

  Future<QuizSession> startSession({
    required QuizMode mode,
    String? worldId,
    String? nodeId,
    required List<QuizQuestion> questions,
  }) async {
    final SupabaseClient? client = SupabaseService.client;
    if (client == null) {
      throw StateError('Supabase is not configured.');
    }

    final User? user = client.auth.currentUser;
    if (user == null) {
      throw StateError('No signed-in user.');
    }

    final Map<String, dynamic> sessionPayload = <String, dynamic>{
      'profile_id': user.id,
      'mode': quizModeToString(mode),
      'world_id': worldId,
      'node_id': nodeId,
    };

    final Map<String, dynamic> sessionRow = await client
        .from('game_sessions')
        .insert(sessionPayload)
        .select('id')
        .single();

    final String sessionId = sessionRow['id'] as String;

    if (questions.isEmpty) {
      return QuizSession(id: sessionId, mode: mode, entries: const []);
    }

    final List<Map<String, dynamic>> sessionQuestionPayload =
        <Map<String, dynamic>>[];
    for (int i = 0; i < questions.length; i += 1) {
      sessionQuestionPayload.add(<String, dynamic>{
        'session_id': sessionId,
        'question_id': questions[i].id,
        'question_order': i + 1,
      });
    }

    final List<dynamic> sessionRows = await client
        .from('session_questions')
        .insert(sessionQuestionPayload)
        .select('id, question_id, question_order');

    final Map<String, QuizQuestion> questionMap = <String, QuizQuestion>{};
    for (final QuizQuestion question in questions) {
      questionMap[question.id] = question;
    }

    final List<SessionQuestionEntry> entries =
        sessionRows
            .map((row) => row as Map<String, dynamic>)
            .map((row) {
              final String questionId = row['question_id'] as String? ?? '';
              final QuizQuestion? question = questionMap[questionId];
              if (question == null) {
                return null;
              }
              return SessionQuestionEntry(
                sessionQuestionId: row['id'] as String? ?? '',
                question: question,
                orderIndex: _toInt(row['question_order'], fallback: 1),
              );
            })
            .whereType<SessionQuestionEntry>()
            .toList()
          ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

    return QuizSession(id: sessionId, mode: mode, entries: entries);
  }

  Future<void> recordAnswer({
    required SessionQuestionEntry entry,
    required String rawAnswer,
    required bool isCorrect,
    int scoreDelta = 0,
    bool isSkipped = false,
  }) async {
    final SupabaseClient? client = SupabaseService.client;
    if (client == null) {
      throw StateError('Supabase is not configured.');
    }

    final User? user = client.auth.currentUser;
    if (user == null) {
      throw StateError('No signed-in user.');
    }

    await client
        .from('session_questions')
        .update(<String, dynamic>{
          'answered_at': DateTime.now().toIso8601String(),
          'is_skipped': isSkipped,
        })
        .eq('id', entry.sessionQuestionId);

    final String normalized = normalizeAnswer(rawAnswer);

    await client.from('answers').insert(<String, dynamic>{
      'session_question_id': entry.sessionQuestionId,
      'profile_id': user.id,
      'raw_answer': rawAnswer,
      'normalized_answer': normalized,
      'is_correct': isCorrect,
      'score_delta': scoreDelta,
    });
  }

  Future<SessionFinishResult> finishSession({
    required String sessionId,
    required int score,
    required int correctCount,
    required int wrongCount,
    required int skippedCount,
    bool updateProfileScore = true,
    int? xpEarned,
    int coinsEarned = 0,
  }) async {
    final SupabaseClient? client = SupabaseService.client;
    if (client == null) {
      throw StateError('Supabase is not configured.');
    }

    final User? user = client.auth.currentUser;
    if (user == null) {
      throw StateError('No signed-in user.');
    }

    if (!updateProfileScore) {
      await client
          .from('game_sessions')
          .update(<String, dynamic>{
            'ended_at': DateTime.now().toIso8601String(),
            'status': 'completed',
            'score': 0,
            'correct_count': correctCount,
            'wrong_count': wrongCount,
            'skipped_count': skippedCount,
          })
          .eq('id', sessionId);

      return SessionFinishResult(
        xpEarned: 0,
        coinsEarned: 0,
        levelReward: resolveLevelReward(previousLevel: 1, newLevel: 1),
      );
    }

    final Map<String, dynamic> profileRow = await client
        .from('profiles')
        .select('xp_total, level, total_score, coins, gems')
        .eq('id', user.id)
        .single();

    final int currentXp = _toInt(profileRow['xp_total']);
    final int currentLevel = _toInt(profileRow['level'], fallback: 1);
    final int currentTotal = _toInt(profileRow['total_score']);
    final int currentCoins = _toInt(profileRow['coins']);
    final int currentGems = _toInt(profileRow['gems']);
    final int profileXpEarned = xpEarned ?? score;

    await client
        .from('game_sessions')
        .update(<String, dynamic>{
          'ended_at': DateTime.now().toIso8601String(),
          'status': 'completed',
          'score': profileXpEarned,
          'correct_count': correctCount,
          'wrong_count': wrongCount,
          'skipped_count': skippedCount,
        })
        .eq('id', sessionId);

    final int newXp = currentXp + profileXpEarned;
    final int newTotal = currentTotal + profileXpEarned;
    final int newLevel = resolveProfileLevel(newXp);
    final LevelReward levelReward = resolveLevelReward(
      previousLevel: currentLevel,
      newLevel: newLevel,
    );
    final int newCoins = currentCoins + coinsEarned + levelReward.bonusCoins;
    final int newGems = currentGems + levelReward.bonusGems;

    await client
        .from('profiles')
        .update(<String, dynamic>{
          'xp_total': newXp,
          'total_score': newTotal,
          'level': newLevel,
          'coins': newCoins,
          'gems': newGems,
        })
        .eq('id', user.id);

    return SessionFinishResult(
      xpEarned: profileXpEarned,
      coinsEarned: coinsEarned,
      levelReward: levelReward,
    );
  }

  Future<void> abandonSession(String sessionId) async {
    final SupabaseClient? client = SupabaseService.client;
    if (client == null) {
      throw StateError('Supabase is not configured.');
    }

    final User? user = client.auth.currentUser;
    if (user == null) {
      throw StateError('No signed-in user.');
    }

    await client
        .from('game_sessions')
        .delete()
        .eq('id', sessionId)
        .eq('profile_id', user.id);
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
