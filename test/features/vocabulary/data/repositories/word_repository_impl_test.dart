import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:talktalk/core/database/app_database.dart';
import 'package:talktalk/core/storage/api_key_storage.dart';
import 'package:talktalk/features/vocabulary/data/datasources/magic_fill/gemini_remote_datasource.dart';
import 'package:talktalk/features/vocabulary/data/datasources/magic_fill/magic_fill_parser.dart';
import 'package:talktalk/features/vocabulary/data/datasources/word_local_datasource.dart';
import 'package:talktalk/features/vocabulary/data/repositories/word_repository_impl.dart';
import 'package:talktalk/features/vocabulary/domain/entities/ai_result.dart';

class FakeKeyStorage implements ApiKeyStorage {
  FakeKeyStorage(this.key);

  String? key;

  @override
  Future<String?> read() async => key;

  @override
  Future<void> write(String key) async => this.key = key;

  @override
  Future<void> delete() async => key = null;
}

/// Answers each request with the next item from [responses]:
/// either [MagicFillFields] or an [AiFailureReason] to throw.
class FakeGemini extends GeminiRemoteDataSource {
  FakeGemini(this.responses) : super(http.Client());

  final List<Object> responses;
  int calls = 0;

  @override
  Future<MagicFillFields> fetch({
    required String term,
    required String apiKey,
  }) async {
    final response = responses[calls++];
    if (response is AiFailureReason) throw MagicFillException(response);
    return response as MagicFillFields;
  }
}

const MagicFillFields goodFields = (
  definition: 'компроміс',
  contextSentence: 'Every design is a trade-off.',
  category: 'Tech & CS',
);

const MagicFillFields fieldsWithoutTerm = (
  definition: 'компроміс',
  contextSentence: 'No term here.',
  category: 'Tech & CS',
);

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Database db;

  setUp(() async {
    db = await openAppDatabase(path: inMemoryDatabasePath);
  });

  tearDown(() => db.close());

  WordRepositoryImpl repository(FakeGemini gemini, {String? key = 'key'}) =>
      WordRepositoryImpl(
        local: WordLocalDataSource(db),
        gemini: gemini,
        keyStorage: FakeKeyStorage(key),
      );

  AiFailureReason? failureReason(AiResult result) =>
      result is AiFailure ? result.reason : null;

  test('returns noKey without calling Gemini', () async {
    final gemini = FakeGemini([]);

    final result = await repository(gemini, key: null).magicFill('trade-off');

    expect(failureReason(result), AiFailureReason.noKey);
    expect(gemini.calls, 0);
  });

  test('returns validated data on success', () async {
    final gemini = FakeGemini([goodFields]);

    final result = await repository(gemini).magicFill('trade-off');

    expect(result, isA<AiSuccess>());
    expect(gemini.calls, 1);
  });

  test('retries once after a temporary server error', () async {
    final gemini = FakeGemini([AiFailureReason.serverError, goodFields]);

    final result = await repository(gemini).magicFill('trade-off');

    expect(result, isA<AiSuccess>());
    expect(gemini.calls, 2);
  });

  test('retries once when the answer fails validation', () async {
    final gemini = FakeGemini([fieldsWithoutTerm, goodFields]);

    final result = await repository(gemini).magicFill('trade-off');

    expect(result, isA<AiSuccess>());
    expect(gemini.calls, 2);
  });

  test('gives up after the second failure', () async {
    final gemini = FakeGemini([
      AiFailureReason.timeout,
      AiFailureReason.timeout,
    ]);

    final result = await repository(gemini).magicFill('trade-off');

    expect(failureReason(result), AiFailureReason.timeout);
    expect(gemini.calls, 2);
  });

  test('does not retry an invalid key', () async {
    final gemini = FakeGemini([AiFailureReason.invalidKey]);

    final result = await repository(gemini).magicFill('trade-off');

    expect(failureReason(result), AiFailureReason.invalidKey);
    expect(gemini.calls, 1);
  });
}
