import 'package:wordquest/shared/models/quiz_models.dart';

class ProfileSummary {
  const ProfileSummary({
    required this.id,
    required this.displayName,
    required this.level,
    required this.xpTotal,
    required this.streakDays,
    required this.totalScore,
    required this.coins,
    required this.gems,
  });

  final String id;
  final String displayName;
  final int level;
  final int xpTotal;
  final int streakDays;
  final int totalScore;
  final int coins;
  final int gems;

  factory ProfileSummary.fromJson(Map<String, dynamic> json) {
    final int xpTotal = _toInt(json['xp_total']);
    return ProfileSummary(
      id: json['id'] as String? ?? '',
      displayName: json['display_name'] as String? ?? 'Player',
      level: resolveProfileLevel(xpTotal),
      xpTotal: xpTotal,
      streakDays: _toInt(json['streak_days']),
      totalScore: _toInt(json['total_score']),
      coins: _toInt(json['coins']),
      gems: _toInt(json['gems']),
    );
  }
}

int _toInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

class SessionSummary {
  const SessionSummary({
    required this.id,
    required this.mode,
    required this.score,
    required this.correctCount,
    required this.wrongCount,
    required this.skippedCount,
    required this.endedAt,
  });

  final String id;
  final String mode;
  final int score;
  final int correctCount;
  final int wrongCount;
  final int skippedCount;
  final DateTime? endedAt;

  int get totalAnswers => correctCount + wrongCount + skippedCount;
}

class ProfileSnapshot {
  const ProfileSnapshot({required this.profile, required this.sessions});

  final ProfileSummary profile;
  final List<SessionSummary> sessions;
}
