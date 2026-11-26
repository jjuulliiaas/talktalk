import 'package:talktalk/features/vocabulary/domain/entities/ai_result.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_category.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_entry.dart';
import 'package:talktalk/features/vocabulary/domain/repositories/word_repository.dart';

/// In-memory [WordRepository] for provider and widget tests.
class FakeWordRepository implements WordRepository {
  final List<WordEntry> saved = [];
  String? lastQuery;
  WordCategory? lastCategory;
  int _nextId = 1;

  @override
  Future<List<WordEntry>> getWords({
    String query = '',
    WordCategory? category,
  }) async {
    lastQuery = query;
    lastCategory = category;
    return List.of(saved);
  }

  @override
  Future<WordEntry> addWord(WordEntry entry) async {
    final withId = entry.copyWith(id: _nextId++);
    saved.add(withId);
    return withId;
  }

  @override
  Future<void> updateWord(WordEntry entry) async {
    final index = saved.indexWhere((w) => w.id == entry.id);
    saved[index] = entry;
  }

  @override
  Future<void> deleteWord(int id) async => saved.removeWhere((w) => w.id == id);

  @override
  Future<List<WordEntry>> getDueWords(DateTime now) async => [];

  @override
  Future<AiResult> magicFill(String term) => throw UnimplementedError();
}
