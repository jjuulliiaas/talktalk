import 'package:flutter_test/flutter_test.dart';
import 'package:talktalk/features/vocabulary/domain/services/review_scheduler.dart';

void main() {
  final now = DateTime(2026, 11, 25, 12);

  test('new word: "I know it" moves to level 1 and comes back in 1 day', () {
    expect(scheduleNextReview(currentLevel: 0, mastered: true, now: now), (
      level: 1,
      nextReviewAt: DateTime(2026, 11, 26, 12),
    ));
  });

  test('level 1: moves to level 2 and comes back in 3 days', () {
    expect(scheduleNextReview(currentLevel: 1, mastered: true, now: now), (
      level: 2,
      nextReviewAt: DateTime(2026, 11, 28, 12),
    ));
  });

  test('level 2: moves to level 3 and comes back in 7 days', () {
    expect(scheduleNextReview(currentLevel: 2, mastered: true, now: now), (
      level: 3,
      nextReviewAt: DateTime(2026, 12, 2, 12),
    ));
  });

  test('max level stays at max and comes back in 14 days', () {
    expect(scheduleNextReview(currentLevel: 3, mastered: true, now: now), (
      level: 3,
      nextReviewAt: DateTime(2026, 12, 9, 12),
    ));
  });

  test('"I forgot" resets even a mastered word and retries in 4 hours', () {
    expect(scheduleNextReview(currentLevel: 3, mastered: false, now: now), (
      level: 0,
      nextReviewAt: DateTime(2026, 11, 25, 16),
    ));
  });
}
