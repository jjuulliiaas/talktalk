import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:talktalk/features/vocabulary/data/datasources/magic_fill/magic_fill_parser.dart';

String geminiBody(String text) => jsonEncode({
  'candidates': [
    {
      'content': {
        'parts': [
          {'text': text},
        ],
      },
    },
  ],
});

void main() {
  test('parses a valid response', () {
    final body = geminiBody(
      jsonEncode({
        'definition': 'компроміс',
        'contextSentence': 'Every design is a trade-off.',
        'category': 'Tech & CS',
      }),
    );

    expect(parseMagicFillResponse(body), (
      definition: 'компроміс',
      contextSentence: 'Every design is a trade-off.',
      category: 'Tech & CS',
    ));
  });

  test('returns null when the model text is not JSON', () {
    expect(parseMagicFillResponse(geminiBody('Sorry, I cannot help.')), isNull);
  });

  test('returns null when a field is missing', () {
    final body = geminiBody(jsonEncode({'definition': 'компроміс'}));
    expect(parseMagicFillResponse(body), isNull);
  });

  test('returns null when a field has the wrong type', () {
    final body = geminiBody(
      jsonEncode({
        'definition': 'компроміс',
        'contextSentence': 42,
        'category': 'Tech & CS',
      }),
    );
    expect(parseMagicFillResponse(body), isNull);
  });

  test('returns null when there are no candidates (e.g. blocked)', () {
    expect(
      parseMagicFillResponse(jsonEncode({'candidates': <Object>[]})),
      isNull,
    );
  });

  test('returns null when the body is not JSON', () {
    expect(parseMagicFillResponse('<html>502 Bad Gateway</html>'), isNull);
  });
}
