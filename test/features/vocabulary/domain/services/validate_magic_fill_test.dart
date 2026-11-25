import 'package:flutter_test/flutter_test.dart';
import 'package:talktalk/features/vocabulary/domain/entities/ai_result.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_category.dart';
import 'package:talktalk/features/vocabulary/domain/services/validate_magic_fill.dart';

void main() {
  AiResult validate({
    String term = 'trade-off',
    String definition = 'компроміс',
    String contextSentence = 'Every design is a trade-off.',
    String category = 'Tech & CS',
  }) => validateMagicFill(
    term: term,
    definition: definition,
    contextSentence: contextSentence,
    category: category,
  );

  test('accepts a valid response and trims the values', () {
    final result = validate(
      definition: '  компроміс ',
      contextSentence: ' Every design is a trade-off. ',
    );

    expect(result, isA<AiSuccess>());
    final data = (result as AiSuccess).data;
    expect(data.definition, 'компроміс');
    expect(data.contextSentence, 'Every design is a trade-off.');
    expect(data.category, WordCategory.techCs);
  });

  test('rejects an empty definition', () {
    expect(validate(definition: '   '), isA<AiFailure>());
  });

  test('rejects an empty sentence', () {
    expect(validate(contextSentence: ''), isA<AiFailure>());
  });

  test('rejects an unknown category', () {
    expect(validate(category: 'Science'), isA<AiFailure>());
  });

  test('rejects a sentence without the term', () {
    expect(
      validate(term: 'deprecate', contextSentence: 'This API is deprecated.'),
      isA<AiFailure>(),
    );
  });
}
