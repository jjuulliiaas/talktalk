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

Future<AiResult> enrichWith(MockClient client) =>
    GeminiRemoteDataSource(client).enrich(term: 'trade-off', apiKey: 'key');

AiFailureKind? failureKind(AiResult result) =>
    result is AiFailure ? result.kind : null;

void main() {
  test('returns data for a valid response and decodes UTF-8', () async {
    final client = MockClient(
      (_) async => jsonResponse(geminiBody(validFields), 200),
    );

    final result = await enrichWith(client);

    expect(result, isA<AiSuccess>());
    expect((result as AiSuccess).data.definition, 'компроміс');
  });

  test('sends the key in a header and the term as the user message', () async {
    late http.Request sent;
    final client = MockClient((request) async {
      sent = request;
      return jsonResponse(geminiBody(validFields), 200);
    });

    await enrichWith(client);

    expect(sent.headers['x-goog-api-key'], 'key');
    expect(sent.url.query, isEmpty);
    expect(sent.body, contains('"text":"trade-off"'));
  });

  test('returns badResponse when the answer fails validation', () async {
    final client = MockClient(
      (_) async => jsonResponse(
        geminiBody({...validFields, 'contextSentence': 'No term here.'}),
        200,
      ),
    );
    expect(failureKind(await enrichWith(client)), AiFailureKind.badResponse);
  });

  test('maps HTTP status codes to failure kinds', () async {
    final cases = {
      400: AiFailureKind.invalidKey,
      403: AiFailureKind.invalidKey,
      429: AiFailureKind.rateLimit,
      503: AiFailureKind.serverError,
      404: AiFailureKind.badResponse,
    };
    for (final entry in cases.entries) {
      final client = MockClient((_) async => http.Response('', entry.key));
      expect(
        failureKind(await enrichWith(client)),
        entry.value,
        reason: 'status ${entry.key}',
      );
    }
  });

  test('returns offline when the request cannot be sent', () async {
    final client = MockClient((_) => throw http.ClientException('no network'));
    expect(failureKind(await enrichWith(client)), AiFailureKind.offline);
  });

  test('returns timeout when Gemini answers too slowly', () async {
    final client = MockClient((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      return jsonResponse(geminiBody(validFields), 200);
    });
    final dataSource = GeminiRemoteDataSource(
      client,
      timeout: const Duration(milliseconds: 10),
    );

    final result = await dataSource.enrich(term: 'trade-off', apiKey: 'key');

    expect(failureKind(result), AiFailureKind.timeout);
  });
}
