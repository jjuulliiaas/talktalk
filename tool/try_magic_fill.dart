// Sends real Magic Fill requests to Gemini and prints the results.
//
// Usage (the key is read from the environment, never from code):
//   read -s GEMINI_API_KEY && export GEMINI_API_KEY
//   dart run tool/try_magic_fill.dart trade-off "break the ice" cache

import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:talktalk/features/vocabulary/data/datasources/magic_fill/gemini_remote_datasource.dart';
import 'package:talktalk/features/vocabulary/domain/entities/ai_result.dart';
import 'package:talktalk/features/vocabulary/domain/services/validate_magic_fill.dart';

Future<void> main(List<String> args) async {
  final apiKey = Platform.environment['GEMINI_API_KEY'];
  if (apiKey == null || apiKey.isEmpty) {
    stderr.writeln('Set GEMINI_API_KEY first (see the usage comment).');
    exit(1);
  }

  final terms = args.isEmpty ? ['trade-off'] : args;
  final client = http.Client();
  final dataSource = GeminiRemoteDataSource(client);

  for (final term in terms) {
    final stopwatch = Stopwatch()..start();
    final result = await _magicFillOnce(dataSource, term, apiKey);
    final ms = stopwatch.elapsedMilliseconds;

    switch (result) {
      case final AiSuccess success:
        stdout
          ..writeln('✅ $term  (${ms}ms)')
          ..writeln('   definition: ${success.data.definition}')
          ..writeln('   sentence:   ${success.data.contextSentence}')
          ..writeln('   category:   ${success.data.category.label}');
      case final AiFailure failure:
        stdout.writeln('❌ $term  (${ms}ms)  ${failure.reason.name}');
    }
  }

  client.close();
}

/// One attempt without retries, so the script shows raw model behaviour.
Future<AiResult> _magicFillOnce(
  GeminiRemoteDataSource dataSource,
  String term,
  String apiKey,
) async {
  try {
    final fields = await dataSource.fetch(term: term, apiKey: apiKey);
    return validateMagicFill(
      term: term,
      definition: fields.definition,
      contextSentence: fields.contextSentence,
      category: fields.category,
    );
  } on MagicFillException catch (e) {
    return AiFailure(e.reason);
  }
}
