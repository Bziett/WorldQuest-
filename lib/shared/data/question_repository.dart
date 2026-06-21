import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:wordquest/core/services/supabase_service.dart';
import 'package:wordquest/shared/models/quiz_models.dart';

class QuestionRepository {
  const QuestionRepository();

  static final Map<String, String> _categoryCache = <String, String>{};

  Future<List<QuizQuestion>> fetchQuestions({
    required QuizMode mode,
    String? worldId,
    String? nodeId,
    String? categoryCode,
    int? difficultyId,
    int limit = 5,
  }) async {
    final SupabaseClient? client = SupabaseService.client;
    if (client == null) {
      throw StateError('Supabase is not configured.');
    }

    final String modeValue = quizModeToString(mode);
    PostgrestFilterBuilder<dynamic> query = client
        .from('questions')
        .select('id, clue, answer, payload_json')
        .eq('is_active', true)
        .eq('mode', modeValue);

    if (worldId != null) {
      query = query.eq('world_id', worldId);
    }

    if (nodeId != null) {
      query = query.eq('node_id', nodeId);
    }

    if (difficultyId != null) {
      query = query.eq('difficulty_id', difficultyId);
    }

    if (categoryCode != null && categoryCode.trim().isNotEmpty) {
      final String? categoryId = await _resolveCategoryId(
        client,
        categoryCode.trim(),
      );
      if (categoryId != null) {
        query = query.eq('category_id', categoryId);
      }
    }

    final List<dynamic> rows = await query.order('created_at').limit(limit);
    final List<QuizQuestion> questions = rows
        .map((row) => QuizQuestion.fromJson(row as Map<String, dynamic>))
        .where((question) => question.id.isNotEmpty)
        .toList();

    return questions;
  }

  Future<String?> _resolveCategoryId(
    SupabaseClient client,
    String categoryCode,
  ) async {
    if (_categoryCache.containsKey(categoryCode)) {
      return _categoryCache[categoryCode];
    }

    final List<dynamic> rows = await client
        .from('categories')
        .select('id')
        .eq('code', categoryCode)
        .limit(1);

    if (rows.isEmpty) {
      return null;
    }

    final String? categoryId =
        (rows.first as Map<String, dynamic>)['id'] as String?;
    if (categoryId != null && categoryId.isNotEmpty) {
      _categoryCache[categoryCode] = categoryId;
    }
    return categoryId;
  }
}
