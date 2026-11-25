import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:talktalk/features/vocabulary/data/datasources/magic_fill/magic_fill_parser.dart';
import 'package:talktalk/features/vocabulary/data/datasources/magic_fill/magic_fill_prompt.dart';
import 'package:talktalk/features/vocabulary/domain/entities/ai_result.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_category.dart';
import 'package:talktalk/features/vocabulary/domain/services/validate_magic_fill.dart';

class GeminiRemoteDataSource {
  GeminiRemoteDataSource(
    this._client, {
    this.timeout = const Duration(seconds: 15),
  });

  final http.Client _client;
  final Duration timeout;

  static final Uri _uri = Uri.parse(
    'https://generativelanguage.googleapis.com/v1beta/models/'
    '$kGeminiModel:generateContent',
  );

  Future<AiResult> enrich({
    required String term,
    required String apiKey,
  }) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            _uri,
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': apiKey,
            },
            body: jsonEncode(_requestBody(term)),
          )
          .timeout(timeout);
    } on TimeoutException {
      return const AiFailure(AiFailureKind.timeout);
    } on http.ClientException {
      return const AiFailure(AiFailureKind.offline);
    }

    switch (response.statusCode) {
      case 200:
        return _parse(term, utf8.decode(response.bodyBytes));
      case 400 || 403:
        return const AiFailure(AiFailureKind.invalidKey);
      case 429:
        return const AiFailure(AiFailureKind.rateLimit);
      case >= 500:
        return const AiFailure(AiFailureKind.serverError);
      default:
        return const AiFailure(AiFailureKind.badResponse);
    }
  }

  AiResult _parse(String term, String body) {
    final fields = parseMagicFillResponse(body);
    if (fields == null) return const AiFailure(AiFailureKind.badResponse);

    return validateMagicFill(
      term: term,
      definition: fields.definition,
      contextSentence: fields.contextSentence,
      category: fields.category,
    );
  }

  Map<String, Object> _requestBody(String term) => {
    'systemInstruction': {
      'parts': [
        {'text': kMagicFillSystemPrompt},
      ],
    },
    'contents': [
      {
        'role': 'user',
        'parts': [
          {'text': term},
        ],
      },
    ],
    'generationConfig': {
      'responseMimeType': 'application/json',
      'responseSchema': {
        'type': 'OBJECT',
        'properties': {
          'definition': {'type': 'STRING'},
          'contextSentence': {'type': 'STRING'},
          'category': {
            'type': 'STRING',
            'enum': [
              for (final category in WordCategory.values) category.label,
            ],
          },
        },
        'required': ['definition', 'contextSentence', 'category'],
      },
    },
  };
}
