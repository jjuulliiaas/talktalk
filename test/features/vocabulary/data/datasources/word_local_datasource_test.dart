import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:talktalk/core/database/app_database.dart';
import 'package:talktalk/features/vocabulary/data/datasources/word_local_datasource.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_category.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_entry.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Database db;
  late WordLocalDataSource dataSource;

  setUp(() async {
    db = await openAppDatabase(path: inMemoryDatabasePath);
    dataSource = WordLocalDataSource(db);
  });

  tearDown(() => db.close());

  WordEntry word(
    String term, {
    String? definition,
    WordCategory category = WordCategory.general,
    DateTime? createdAt,
    DateTime? nextReviewAt,
  }) {
    final date = createdAt ?? DateTime(2026, 11, 25);
    return WordEntry(
      term: term,
      definition: definition,
      category: category,
      createdAt: date,
      nextReviewAt: nextReviewAt ?? date,
    );
  }

  List<String> terms(List<WordEntry> words) => [for (final w in words) w.term];

  test('insert returns the word with its new id', () async {
    final saved = await dataSource.insert(word('cache'));
    expect(saved.id, isNotNull);
  });

  test('getWords returns the newest words first', () async {
    await dataSource.insert(word('old', createdAt: DateTime(2026, 11, 1)));
    await dataSource.insert(word('new', createdAt: DateTime(2026, 11, 20)));

    expect(terms(await dataSource.getWords()), ['new', 'old']);
  });

  test('search matches the term or the definition, ignoring case', () async {
    await dataSource.insert(word('cache', definition: 'кеш'));
    await dataSource.insert(word('branch', definition: 'гілка'));
    await dataSource.insert(word('Backup', definition: 'резервна копія'));

    expect(terms(await dataSource.getWords(query: 'bac')), ['Backup']);
    expect(terms(await dataSource.getWords(query: 'гілка')), ['branch']);
  });

  test('filters by category', () async {
    await dataSource.insert(word('cache', category: WordCategory.techCs));
    await dataSource.insert(
      word('break the ice', category: WordCategory.idioms),
    );

    final idioms = await dataSource.getWords(category: WordCategory.idioms);

    expect(terms(idioms), ['break the ice']);
  });

  test('getDueWords returns only words whose time has come', () async {
    final now = DateTime(2026, 11, 25, 12);
    await dataSource.insert(word('late', nextReviewAt: DateTime(2026, 11, 20)));
    await dataSource.insert(word('due', nextReviewAt: now));
    await dataSource.insert(
      word('future', nextReviewAt: DateTime(2026, 11, 26)),
    );

    expect(terms(await dataSource.getDueWords(now)), ['late', 'due']);
  });

  test('update saves changes and delete removes the word', () async {
    final saved = await dataSource.insert(word('cache'));

    await dataSource.update(saved.copyWith(isFavorite: true));
    expect((await dataSource.getWords()).single.isFavorite, isTrue);

    await dataSource.delete(saved.id!);
    expect(await dataSource.getWords(), isEmpty);
  });
}
