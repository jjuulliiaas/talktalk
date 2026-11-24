import 'package:flutter_test/flutter_test.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_category.dart';

void main() {
  test('parses a label ignoring case and spaces', () {
    expect(WordCategory.tryParseLabel(' tech & cs '), WordCategory.techCs);
  });

  test('returns null for an unknown label', () {
    expect(WordCategory.tryParseLabel('Science'), isNull);
  });
}
