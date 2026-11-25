import 'package:flutter_test/flutter_test.dart';
import 'package:talktalk/features/vocabulary/domain/services/build_cloze.dart';

void main() {
  test('replaces the term with a gap', () {
    expect(
      buildCloze('Every design is a trade-off.', 'trade-off'),
      'Every design is a [___].',
    );
  });

  test('ignores case', () {
    expect(
      buildCloze('Trade-off analysis matters.', 'trade-off'),
      '[___] analysis matters.',
    );
  });

  test('replaces every occurrence', () {
    expect(
      buildCloze('Clear the cache, then the cache rebuilds.', 'cache'),
      'Clear the [___], then the [___] rebuilds.',
    );
  });

  test('replaces a multi-word idiom', () {
    expect(
      buildCloze('Jokes help break the ice at meetings.', 'break the ice'),
      'Jokes help [___] at meetings.',
    );
  });

  test('handles terms with regex symbols', () {
    expect(buildCloze('I write C++ daily.', 'C++'), 'I write [___] daily.');
  });

  test('does not match the term inside another word', () {
    expect(buildCloze('This is artificial intelligence.', 'art'), isNull);
  });

  test('returns null for a different word form', () {
    expect(buildCloze('This API is deprecated.', 'deprecate'), isNull);
  });

  test('returns null when the term is missing', () {
    expect(buildCloze('Nothing to see here.', 'cache'), isNull);
  });

  test('returns null for an empty term', () {
    expect(buildCloze('Any sentence.', '  '), isNull);
  });
}
