import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

abstract final class WordsTable {
  static const String name = 'words';

  static const String id = 'id';
  static const String term = 'term';
  static const String definition = 'definition';
  static const String contextSentence = 'context_sentence';
  static const String clozeSentence = 'cloze_sentence';
  static const String category = 'category';
  static const String repetitionLevel = 'repetition_level';
  static const String nextReviewAt = 'next_review_at';
  static const String createdAt = 'created_at';
  static const String isFavorite = 'is_favorite';
}

/// Opens the app database. Tests pass [inMemoryDatabasePath].
Future<Database> openAppDatabase({String? path}) async {
  final dbPath = path ?? p.join(await getDatabasesPath(), 'talktalk.db');

  return openDatabase(
    dbPath,
    version: 1,
    onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE ${WordsTable.name} (
          ${WordsTable.id} INTEGER PRIMARY KEY AUTOINCREMENT,
          ${WordsTable.term} TEXT NOT NULL,
          ${WordsTable.definition} TEXT,
          ${WordsTable.contextSentence} TEXT,
          ${WordsTable.clozeSentence} TEXT,
          ${WordsTable.category} TEXT NOT NULL,
          ${WordsTable.repetitionLevel} INTEGER NOT NULL DEFAULT 0,
          ${WordsTable.nextReviewAt} INTEGER NOT NULL,
          ${WordsTable.createdAt} INTEGER NOT NULL,
          ${WordsTable.isFavorite} INTEGER NOT NULL DEFAULT 0
        )
      ''');
      await db.execute(
        'CREATE INDEX idx_words_next_review_at '
        'ON ${WordsTable.name} (${WordsTable.nextReviewAt})',
      );
    },
  );
}
