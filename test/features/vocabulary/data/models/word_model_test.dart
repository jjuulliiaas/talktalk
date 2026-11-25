import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:talktalk/core/database/app_database.dart';
import 'package:talktalk/features/vocabulary/data/models/word_model.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_category.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_entry.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Database db;

  setUp(() async {
    db = await openAppDatabase(path: inMemoryDatabasePath);
  });

  tearDown(() => db.close());

  Future<WordEntry> saveAndRead(WordEntry entry) async {
    await db.insert(WordsTable.name, WordModel.toMap(entry));
    final rows = await db.query(WordsTable.name);
    return WordModel.fromMap(rows.single);
  }

  test('a full word is read back exactly as it was saved', () async {
    final entry = WordEntry(
      term: 'break the ice',
      definition: 'розрядити атмосферу',
      contextSentence: 'A joke can break the ice.',
      clozeSentence: 'A joke can [___].',
      category: WordCategory.idioms,
      repetitionLevel: 2,
      nextReviewAt: DateTime(2026, 11, 28, 12),
      createdAt: DateTime(2026, 11, 25, 9, 30),
      isFavorite: true,
    );

    final read = await saveAndRead(entry);

    expect(read.term, entry.term);
    expect(read.definition, entry.definition);
    expect(read.contextSentence, entry.contextSentence);
    expect(read.clozeSentence, entry.clozeSentence);
    expect(read.category, WordCategory.idioms);
    expect(read.repetitionLevel, 2);
    expect(read.nextReviewAt, entry.nextReviewAt);
    expect(read.createdAt, entry.createdAt);
    expect(read.isFavorite, isTrue);
  });

  test('a new word gets an id and keeps empty fields empty', () async {
    final now = DateTime(2026, 11, 25);
    final entry = WordEntry(term: 'cache', nextReviewAt: now, createdAt: now);

    final read = await saveAndRead(entry);

    expect(read.id, isNotNull);
    expect(read.definition, isNull);
    expect(read.clozeSentence, isNull);
    expect(read.isFavorite, isFalse);
  });
}
