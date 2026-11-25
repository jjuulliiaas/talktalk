import 'package:flutter_test/flutter_test.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_entry.dart';

void main() {
  final now = DateTime(2026, 11, 24);

  WordEntry newWord() =>
      WordEntry(term: 'trade-off', nextReviewAt: now, createdAt: now);

  test('word saved with only a term needs a definition and has no cloze', () {
    final word = newWord();
    expect(word.needsDefinition, isTrue);
    expect(word.hasCloze, isFalse);
  });

  test('copyWith replaces only the passed fields', () {
    final word = newWord().copyWith(definition: 'компроміс', isFavorite: true);
    expect(word.definition, 'компроміс');
    expect(word.isFavorite, isTrue);
    expect(word.term, 'trade-off');
  });

  test('only the max level counts as mastered', () {
    expect(newWord().isMastered, isFalse);
    expect(
      newWord().copyWith(repetitionLevel: kMaxRepetitionLevel).isMastered,
      isTrue,
    );
  });
}
