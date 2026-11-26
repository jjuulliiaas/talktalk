import 'package:flutter_test/flutter_test.dart';
import 'package:talktalk/features/vocabulary/domain/entities/ai_result.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_category.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_entry.dart';
import 'package:talktalk/features/vocabulary/domain/repositories/word_repository.dart';
import 'package:talktalk/features/vocabulary/presentation/providers/words_provider.dart';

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

WordEntry word(String term) {
  final now = DateTime(2026, 11, 26);
  return WordEntry(term: term, nextReviewAt: now, createdAt: now);
}

void main() {
  late FakeWordRepository repository;
  late WordsProvider provider;

  setUp(() {
    repository = FakeWordRepository();
    provider = WordsProvider(repository);
  });

  test('load shows the words from the repository', () async {
    repository.saved.add(word('cache').copyWith(id: 1));

    await provider.load();

    expect(provider.words.map((w) => w.term), ['cache']);
    expect(provider.isLoading, isFalse);
  });

  test('load notifies twice: loading and loaded', () async {
    var notifications = 0;
    provider.addListener(() => notifications++);

    await provider.load();

    expect(notifications, 2);
  });

  test('selecting a category keeps the search query', () async {
    await provider.search('cache');
    await provider.selectCategory(WordCategory.techCs);

    expect(repository.lastQuery, 'cache');
    expect(repository.lastCategory, WordCategory.techCs);
  });

  test('a new word goes to the top of the list', () async {
    await provider.addWord(word('old'));
    await provider.addWord(word('new'));

    expect(provider.words.map((w) => w.term), ['new', 'old']);
  });

  test('delete removes the word from the list and the repository', () async {
    await provider.addWord(word('cache'));

    await provider.deleteWord(provider.words.single);

    expect(provider.words, isEmpty);
    expect(repository.saved, isEmpty);
  });

  test('toggleFavorite updates the word and notifies the screen', () async {
    await provider.addWord(word('cache'));
    var notified = false;
    provider.addListener(() => notified = true);

    await provider.toggleFavorite(provider.words.single);

    expect(provider.words.single.isFavorite, isTrue);
    expect(repository.saved.single.isFavorite, isTrue);
    expect(notified, isTrue);
  });
}
