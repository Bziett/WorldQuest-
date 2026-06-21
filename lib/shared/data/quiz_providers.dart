import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wordquest/shared/data/question_repository.dart';
import 'package:wordquest/shared/data/quiz_session_repository.dart';
import 'package:wordquest/shared/data/speed_run_repository.dart';

final AutoDisposeProvider<QuestionRepository> questionRepositoryProvider =
    Provider.autoDispose<QuestionRepository>((ref) {
  return const QuestionRepository();
});

final AutoDisposeProvider<QuizSessionRepository> quizSessionRepositoryProvider =
    Provider.autoDispose<QuizSessionRepository>((ref) {
  return const QuizSessionRepository();
});

final AutoDisposeProvider<SpeedRunRepository> speedRunRepositoryProvider =
    Provider.autoDispose<SpeedRunRepository>((ref) {
  return const SpeedRunRepository();
});
