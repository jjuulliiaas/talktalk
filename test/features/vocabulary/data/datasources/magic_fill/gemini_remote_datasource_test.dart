import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:talktalk/features/vocabulary/data/datasources/magic_fill/gemini_remote_datasource.dart';
import 'package:talktalk/features/vocabulary/domain/entities/ai_result.dart';

String geminiBody(Map<String, String> fields) => jsonEncode({
  'candidates': [
    {
      'content': {
        'parts': [
          {'text': jsonEncode(fields)},
        ],
      },
    },
  ],
});

/// Builds a response from raw UTF-8 bytes with no charset header,
/// so the data source must decode the body itself.
http.Response jsonResponse(String body, int status) =>
    http.Response.bytes(utf8.encode(body), status);

const validFields = {
  'definition': 'компроміс',
  'contextSentence': 'Every design is a trade-off.',
  'category': 'Tech & CS',
};

Future<void> fetchWith(MockClient client) =>
    GeminiRemoteDataSource(client).fetch(term: 'trade-off', apiKey: 'key');

Matcher throwsFailure(AiFailureReason reason) => throwsA(
  isA<MagicFillException>().having((e) => e.reason, 'reason', reason),
);

void main() {
  test('returns the fields and decodes UTF-8', () async {
    final client = MockClient(
      (_) async => jsonResponse(geminiBody(validFields), 200),
    );

    final fields = await GeminiRemoteDataSource(
      client,
    ).fetch(term: 'trade-off', apiKey: 'key');

    expect(fields.definition, 'компроміс');
    expect(fields.category, 'Tech & CS');
  });

  test('sends the key in a header and the term as the user message', () async {
    late http.Request sent;
    final client = MockClient((request) async {
      sent = request;
      return jsonResponse(geminiBody(validFields), 200);
    });

    await fetchWith(client);

    expect(sent.headers['x-goog-api-key'], 'key');
    expect(sent.url.query, isEmpty);
    expect(sent.body, contains('"text":"trade-off"'));
  });

  test('throws badResponse when the body has an unexpected shape', () {
    final client = MockClient((_) async => jsonResponse('{}', 200));
    expect(fetchWith(client), throwsFailure(AiFailureReason.badResponse));
  });

  test('maps HTTP status codes to failure reasons', () async {
    final cases = {
      400: AiFailureReason.invalidKey,
      403: AiFailureReason.invalidKey,
      429: AiFailureReason.rateLimit,
      503: AiFailureReason.serverError,
      404: AiFailureReason.badResponse,
    };
    for (final entry in cases.entries) {
      final client = MockClient((_) async => http.Response('', entry.key));
      await expectLater(
        fetchWith(client),
        throwsFailure(entry.value),
        reason: 'status ${entry.key}',
      );
    }
  });

  test('throws offline when the request cannot be sent', () {
    final client = MockClient((_) => throw http.ClientException('no network'));
    expect(fetchWith(client), throwsFailure(AiFailureReason.offline));
  });

  test('throws timeout when Gemini answers too slowly', () {
    final client = MockClient((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      return jsonResponse(geminiBody(validFields), 200);
    });
    final dataSource = GeminiRemoteDataSource(
      client,
      timeout: const Duration(milliseconds: 10),
    );

    expect(
      dataSource.fetch(term: 'trade-off', apiKey: 'key'),
      throwsFailure(AiFailureReason.timeout),
    );
  });
}
