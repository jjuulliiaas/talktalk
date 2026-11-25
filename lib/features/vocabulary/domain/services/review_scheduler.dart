import 'package:talktalk/features/vocabulary/domain/entities/word_entry.dart';

/// Days until the next review after "I know it", by the word's current level.
const List<int> _intervalDays = [1, 3, 7, 14];

const Duration _forgottenRetryDelay = Duration(hours: 4);

typedef ReviewSchedule = ({int level, DateTime nextReviewAt});

ReviewSchedule scheduleNextReview({
  required int currentLevel,
  required bool mastered,
  required DateTime now,
}) {
  if (!mastered) {
    return (level: 0, nextReviewAt: now.add(_forgottenRetryDelay));
  }

  final nextLevel = currentLevel < kMaxRepetitionLevel
      ? currentLevel + 1
      : kMaxRepetitionLevel;
  final days = _intervalDays[currentLevel];

  return (level: nextLevel, nextReviewAt: now.add(Duration(days: days)));
}
