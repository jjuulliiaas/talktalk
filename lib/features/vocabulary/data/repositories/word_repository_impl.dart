import 'package:talktalk/core/storage/api_key_storage.dart';
import 'package:talktalk/features/vocabulary/data/datasources/magic_fill/gemini_remote_datasource.dart';
import 'package:talktalk/features/vocabulary/data/datasources/word_local_datasource.dart';
import 'package:talktalk/features/vocabulary/domain/entities/ai_result.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_category.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_entry.dart';
import 'package:talktalk/features/vocabulary/domain/repositories/word_repository.dart';
import 'package:talktalk/features/vocabulary/domain/services/validate_magic_fill.dart';

class WordRepositoryImpl implements WordRepository {
  WordRepositoryImpl({
    required this._local,
    required this._gemini,
    required this._keyStorage,
  });

  final WordLocalDataSource _local;
  final GeminiRemoteDataSource _gemini;
  final ApiKeyStorage _keyStorage;

  static const Set<AiFailureReason> _retryable = {
    AiFailureReason.serverError,
    AiFailureReason.timeout,
    AiFailureReason.badResponse,
  };

  @override
  Future<List<WordEntry>> getWords({
    String query = '',
    WordCategory? category,
  }) => _local.getWords(query: query, category: category);

  @override
  Future<List<WordEntry>> getDueWords(DateTime now) => _local.getDueWords(now);

  @override
  Future<WordEntry> addWord(WordEntry entry) => _local.insert(entry);

  @override
  Future<void> updateWord(WordEntry entry) => _local.update(entry);

  @override
  Future<void> deleteWord(int id) => _local.delete(id);

  @override
  Future<AiResult> magicFill(String term) async {
    final apiKey = await _keyStorage.read();
    if (apiKey == null || apiKey.trim().isEmpty) {
      return const AiFailure(AiFailureReason.noKey);
    }

    final result = await _requestOnce(term, apiKey);
    if (result is AiFailure && _retryable.contains(result.reason)) {
      return _requestOnce(term, apiKey);
    }
    return result;
  }

  Future<AiResult> _requestOnce(String term, String apiKey) async {
    try {
      final fields = await _gemini.fetch(term: term, apiKey: apiKey);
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
}
