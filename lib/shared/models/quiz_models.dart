enum QuizMode { battle, boss, speed }

String quizModeToString(QuizMode mode) {
  switch (mode) {
    case QuizMode.boss:
      return 'boss';
    case QuizMode.speed:
      return 'speed';
    case QuizMode.battle:
      return 'battle';
  }
}

QuizMode quizModeFromString(String? value) {
  switch (value) {
    case 'boss':
      return QuizMode.boss;
    case 'speed':
      return QuizMode.speed;
    case 'battle':
    default:
      return QuizMode.battle;
  }
}

String normalizeAnswer(String value) {
  return value.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.clue,
    required this.answer,
    required this.choices,
    this.type = 'multiple_choice',
    this.hint,
    this.imageUrl,
    this.imageEmoji,
    this.imageAlt,
    this.imageSourceName,
    this.imageSourceUrl,
    this.matchLeft,
    this.timeLimitSeconds,
  });

  final String id;
  final String clue;
  final String answer;
  final List<String> choices;
  final String type;
  final String? hint;
  final String? imageUrl;
  final String? imageEmoji;
  final String? imageAlt;
  final String? imageSourceName;
  final String? imageSourceUrl;
  final String? matchLeft;
  final int? timeLimitSeconds;

  bool get isMultipleChoice => type == 'multiple_choice' || choices.isNotEmpty;
  bool get isFillBlank => type == 'fill_blank';
  bool get isUnscramble => type == 'unscramble';
  bool get isImageChoice => type == 'image_choice';
  bool get isSynonymMatch => type == 'synonym_match';
  bool get isAntonymMatch => type == 'antonym_match';
  bool get isTopicQuiz => type == 'topic_quiz';

  // Create a copy with new choices (for shuffling)
  QuizQuestion copyWithShuffledChoices() {
    final choices = List<String>.from(this.choices);
    choices.shuffle();
    return QuizQuestion(
      id: id,
      clue: clue,
      answer: answer,
      choices: choices,
      type: type,
      hint: hint,
      imageUrl: imageUrl,
      imageEmoji: imageEmoji,
      imageAlt: imageAlt,
      imageSourceName: imageSourceName,
      imageSourceUrl: imageSourceUrl,
      matchLeft: matchLeft,
      timeLimitSeconds: timeLimitSeconds,
    );
  }

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final String answer = json['answer'] as String? ?? '';
    final Map<String, dynamic> payload =
        (json['payload_json'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    final dynamic rawChoices = payload['choices'];
    final String type = (payload['type'] as String?)?.trim().isNotEmpty == true
        ? (payload['type'] as String).trim()
        : 'multiple_choice';
    final String? hint = (payload['hint'] as String?)?.trim();
    final String? imageUrl = (payload['image_url'] as String?)?.trim();
    final String? imageEmoji = (payload['image_emoji'] as String?)?.trim();
    final String? imageAlt = (payload['image_alt'] as String?)?.trim();
    final String? imageSourceName = (payload['image_source_name'] as String?)
        ?.trim();
    final String? imageSourceUrl = (payload['image_source_url'] as String?)
        ?.trim();
    final String? matchLeft = (payload['match_left'] as String?)?.trim();
    final int? timeLimitSeconds = _optionalInt(payload['time_limit']);
    final List<String> choices = <String>[];
    final Set<String> seen = <String>{};

    void addChoice(String value) {
      final String trimmed = value.trim();
      if (trimmed.isEmpty) {
        return;
      }
      final String key = normalizeAnswer(trimmed);
      if (seen.add(key)) {
        choices.add(trimmed);
      }
    }

    if (rawChoices is List) {
      for (final dynamic value in rawChoices) {
        addChoice(value.toString());
      }
    }
    if (answer.isNotEmpty) {
      addChoice(answer);
    }
    if (choices.isEmpty && answer.isNotEmpty) {
      choices.add(answer);
    }

    return QuizQuestion(
      id: json['id'] as String? ?? '',
      clue: json['clue'] as String? ?? '',
      answer: answer,
      choices: choices,
      type: type,
      hint: hint == null || hint.isEmpty ? null : hint,
      imageUrl: imageUrl == null || imageUrl.isEmpty ? null : imageUrl,
      imageEmoji: imageEmoji == null || imageEmoji.isEmpty ? null : imageEmoji,
      imageAlt: imageAlt == null || imageAlt.isEmpty ? null : imageAlt,
      imageSourceName: imageSourceName == null || imageSourceName.isEmpty
          ? null
          : imageSourceName,
      imageSourceUrl: imageSourceUrl == null || imageSourceUrl.isEmpty
          ? null
          : imageSourceUrl,
      matchLeft: matchLeft == null || matchLeft.isEmpty ? null : matchLeft,
      timeLimitSeconds: timeLimitSeconds,
    );
  }
}

int? _optionalInt(dynamic value) {
  if (value == null) {
    return null;
  }
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse(value.toString());
}

int resolveBattleCoins({
  required int score,
  required int correctCount,
  required bool passed,
  required bool isBoss,
  required bool isReplay,
}) {
  if (isReplay) {
    return 0;
  }
  if (!passed) {
    return (correctCount * 2) + (score ~/ 50);
  }
  final int clearBonus = isBoss ? 20 : 10;
  return clearBonus + (correctCount * 5) + (score ~/ 20);
}

int resolveProfileLevel(int xpTotal) {
  return 1 + (xpTotal ~/ xpPerLevel);
}

const int xpPerLevel = 500;
const int levelUpBonusCoins = 50;
const int levelUpBonusGems = 2;

class LevelProgress {
  const LevelProgress({
    required this.level,
    required this.levelStartXp,
    required this.nextLevelXp,
    required this.currentLevelXp,
    required this.xpRemaining,
    required this.progress,
  });

  final int level;
  final int levelStartXp;
  final int nextLevelXp;
  final int currentLevelXp;
  final int xpRemaining;
  final double progress;
}

LevelProgress resolveLevelProgress(int xpTotal) {
  final int safeXp = xpTotal < 0 ? 0 : xpTotal;
  final int level = resolveProfileLevel(safeXp);
  final int levelStartXp = (level - 1) * xpPerLevel;
  final int nextLevelXp = level * xpPerLevel;
  final int currentLevelXp = safeXp - levelStartXp;
  final int xpRemaining = nextLevelXp - safeXp;
  return LevelProgress(
    level: level,
    levelStartXp: levelStartXp,
    nextLevelXp: nextLevelXp,
    currentLevelXp: currentLevelXp,
    xpRemaining: xpRemaining,
    progress: (currentLevelXp / xpPerLevel).clamp(0, 1).toDouble(),
  );
}

class LevelReward {
  const LevelReward({
    required this.previousLevel,
    required this.newLevel,
    required this.bonusCoins,
    required this.bonusGems,
  });

  final int previousLevel;
  final int newLevel;
  final int bonusCoins;
  final int bonusGems;

  int get levelsGained => newLevel - previousLevel;
  bool get didLevelUp => levelsGained > 0;
}

LevelReward resolveLevelReward({
  required int previousLevel,
  required int newLevel,
}) {
  final int gained = (newLevel - previousLevel).clamp(0, 1000000).toInt();
  return LevelReward(
    previousLevel: previousLevel,
    newLevel: newLevel,
    bonusCoins: gained * levelUpBonusCoins,
    bonusGems: gained * levelUpBonusGems,
  );
}

class SessionFinishResult {
  const SessionFinishResult({
    required this.xpEarned,
    required this.coinsEarned,
    required this.levelReward,
  });

  final int xpEarned;
  final int coinsEarned;
  final LevelReward levelReward;
}

class SessionQuestionEntry {
  const SessionQuestionEntry({
    required this.sessionQuestionId,
    required this.question,
    required this.orderIndex,
  });

  final String sessionQuestionId;
  final QuizQuestion question;
  final int orderIndex;
}

class QuizSession {
  const QuizSession({
    required this.id,
    required this.mode,
    required this.entries,
  });

  final String id;
  final QuizMode mode;
  final List<SessionQuestionEntry> entries;
}

class SpeedRunSummary {
  const SpeedRunSummary({
    required this.dateKey,
    required this.bestScore,
    required this.runScore,
    required this.xpEarned,
    required this.runGems,
    required this.correctCount,
    required this.wrongCount,
    required this.skippedCount,
    required this.attemptsUsed,
    required this.attemptsRemaining,
    required this.isNewBest,
    required this.levelReward,
  });

  final String dateKey;
  final int bestScore;
  final int runScore;
  final int xpEarned;
  final int runGems;
  final int correctCount;
  final int wrongCount;
  final int skippedCount;
  final int attemptsUsed;
  final int attemptsRemaining;
  final bool isNewBest;
  final LevelReward levelReward;
}
