// Measures Magic Fill quality on a fixed set of terms and saves a report.
//
// Usage (the key is read from the environment, never from code):
//   read -s GEMINI_API_KEY && export GEMINI_API_KEY
//   dart run tool/eval_magic_fill.dart

import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:talktalk/features/vocabulary/data/datasources/magic_fill/gemini_remote_datasource.dart';
import 'package:talktalk/features/vocabulary/data/datasources/magic_fill/magic_fill_prompt.dart';
import 'package:talktalk/features/vocabulary/domain/entities/ai_result.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_category.dart';
import 'package:talktalk/features/vocabulary/domain/services/validate_magic_fill.dart';

/// Terms with the category a developer-learner would expect.
const Map<String, WordCategory> _terms = {
  'trade-off': WordCategory.techCs,
  'cache': WordCategory.techCs,
  'branch': WordCategory.techCs,
  'deprecate': WordCategory.techCs,
  'refactor': WordCategory.techCs,
  'latency': WordCategory.techCs,
  'idempotent': WordCategory.techCs,
  'race condition': WordCategory.techCs,
  'edge case': WordCategory.techCs,
  'bottleneck': WordCategory.techCs,
  'hypothesis': WordCategory.academic,
  'empirical': WordCategory.academic,
  'methodology': WordCategory.academic,
  'paradigm': WordCategory.academic,
  'peer review': WordCategory.academic,
  'break the ice': WordCategory.idioms,
  'hit the ground running': WordCategory.idioms,
  'cut corners': WordCategory.idioms,
  'the ball is in your court': WordCategory.idioms,
  'back to square one': WordCategory.idioms,
  'piece of cake': WordCategory.idioms,
  'reliable': WordCategory.general,
  'meanwhile': WordCategory.general,
  'awkward': WordCategory.general,
  'eventually': WordCategory.general,
};

/// Free-tier friendly pause between requests.
const Duration _pause = Duration(seconds: 5);

const Set<AiFailureReason> _retryable = {
  AiFailureReason.serverError,
  AiFailureReason.timeout,
  AiFailureReason.badResponse,
};

class _Row {
  _Row(this.term, this.expected);

  final String term;
  final WordCategory expected;
  AiResult? first;
  AiResult? retry;
  int latencyMs = 0;

  AiResult get finalResult => retry ?? first!;
}

Future<void> main() async {
  final apiKey = Platform.environment['GEMINI_API_KEY'];
  if (apiKey == null || apiKey.isEmpty) {
    stderr.writeln('Set GEMINI_API_KEY first (see the usage comment).');
    exit(1);
  }

  final client = http.Client();
  final dataSource = GeminiRemoteDataSource(client);
  final rows = <_Row>[];

  for (final entry in _terms.entries) {
    final row = _Row(entry.key, entry.value);
    final stopwatch = Stopwatch()..start();
    row.first = await _attempt(dataSource, row.term, apiKey);
    row.latencyMs = stopwatch.elapsedMilliseconds;

    final first = row.first;
    if (first is AiFailure && _retryable.contains(first.reason)) {
      await Future<void>.delayed(_pause);
      row.retry = await _attempt(dataSource, row.term, apiKey);
    }

    rows.add(row);
    stdout.writeln(_line(row));
    await Future<void>.delayed(_pause);
  }
  client.close();

  final report = _report(rows);
  stdout.writeln('\n$report');

  final file = File('eval/magic_fill_v$kMagicFillPromptVersion.md');
  file.writeAsStringSync(report);
  stdout.writeln('Saved to ${file.path}');
}

Future<AiResult> _attempt(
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

String _line(_Row row) {
  final result = row.finalResult;
  if (result is AiSuccess) {
    final data = result.data;
    final match = data.category == row.expected
        ? ''
        : '  (expected ${row.expected.label})';
    final retried = row.retry == null ? '' : '  [after retry]';
    return '✅ ${row.term}  ${row.latencyMs}ms$retried\n'
        '   ${data.definition}\n'
        '   ${data.contextSentence}\n'
        '   ${data.category.label}$match';
  }
  final failure = result as AiFailure;
  return '❌ ${row.term}  ${row.latencyMs}ms  ${failure.reason.name}';
}

int _words(String text) => text.trim().split(RegExp(r'\s+')).length;

String _percent(int part, int total) =>
    total == 0 ? '—' : '${(part * 100 / total).round()}% ($part/$total)';

String _report(List<_Row> rows) {
  final total = rows.length;
  final firstOk = rows.where((r) => r.first is AiSuccess).length;
  final successes = rows
      .map((r) => r.finalResult)
      .whereType<AiSuccess>()
      .map((s) => s.data)
      .toList();
  final finalOk = successes.length;

  final successRows = rows.where((r) => r.finalResult is AiSuccess).toList();
  final categoryOk = successRows
      .where((r) => (r.finalResult as AiSuccess).data.category == r.expected)
      .length;
  final shortDefinition = successes
      .where((d) => _words(d.definition) <= 10)
      .length;
  final consistentFormat = successes.where((d) {
    final text = d.definition.trim();
    return text.isNotEmpty &&
        text[0] == text[0].toLowerCase() &&
        !text.endsWith('.');
  }).length;
  final shortSentence = successes.where((d) {
    final count = _words(d.contextSentence);
    return count >= 8 && count <= 15;
  }).length;

  final latencies =
      rows.where((r) => r.first is AiSuccess).map((r) => r.latencyMs).toList()
        ..sort();
  final median = latencies.isEmpty ? 0 : latencies[latencies.length ~/ 2];
  final slowest = latencies.isEmpty ? 0 : latencies.last;

  final failures = <String, int>{};
  for (final row in rows) {
    final first = row.first;
    if (first is AiFailure) {
      failures[first.reason.name] = (failures[first.reason.name] ?? 0) + 1;
    }
  }

  final date = DateTime.now().toIso8601String().substring(0, 10);
  return '''
# Magic Fill eval — prompt v$kMagicFillPromptVersion, $kGeminiModel ($date)

$total terms: 10 tech, 5 academic, 6 idioms, 4 general. One request per term,
plus one retry for temporary failures (as in the app).

| Metric | Result |
|---|---|
| Valid on the first attempt | ${_percent(firstOk, total)} |
| Valid after one retry (what the user gets) | ${_percent(finalOk, total)} |
| Cloze can be built (term used exactly) | ${_percent(finalOk, total)} — enforced by the validator |
| Category matches expectation | ${_percent(categoryOk, finalOk)} |
| Definition ≤ 10 words | ${_percent(shortDefinition, finalOk)} |
| Definition starts lowercase, no final period | ${_percent(consistentFormat, finalOk)} |
| Sentence 8–15 words | ${_percent(shortSentence, finalOk)} |
| Latency, median / slowest (successful first attempts) | $median ms / $slowest ms |
| First-attempt failures | ${failures.isEmpty ? 'none' : failures.entries.map((e) => '${e.key}: ${e.value}').join(', ')} |
''';
}
