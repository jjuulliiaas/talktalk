import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:talktalk/features/vocabulary/data/datasources/magic_fill/magic_fill_parser.dart';
import 'package:talktalk/features/vocabulary/data/datasources/magic_fill/magic_fill_prompt.dart';
import 'package:talktalk/features/vocabulary/domain/entities/ai_result.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_category.dart';

class MagicFillException implements Exception {
  const MagicFillException(this.reason);

  final AiFailureReason reason;

  @override
  String toString() => 'MagicFillException(${reason.name})';
}

class GeminiRemoteDataSource {
  GeminiRemoteDataSource(
    this._client, {
    this.timeout = const Duration(seconds: 8),
  });

  final http.Client _client;
  final Duration timeout;

  static final Uri _uri = Uri.parse(
    'https://generativelanguage.googleapis.com/v1beta/models/'
    '$kGeminiModel:generateContent',
  );

  Future<MagicFillFields> fetch({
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
      throw const MagicFillException(AiFailureReason.timeout);
    } on http.ClientException {
      throw const MagicFillException(AiFailureReason.offline);
    }

    switch (response.statusCode) {
      case 200:
        final fields = parseMagicFillResponse(utf8.decode(response.bodyBytes));
        if (fields == null) {
          throw const MagicFillException(AiFailureReason.badResponse);
        }
        return fields;
      case 400 || 403:
        throw const MagicFillException(AiFailureReason.invalidKey);
      case 429:
        throw const MagicFillException(AiFailureReason.rateLimit);
      case >= 500:
        throw const MagicFillException(AiFailureReason.serverError);
      default:
        throw const MagicFillException(AiFailureReason.badResponse);
    }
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
