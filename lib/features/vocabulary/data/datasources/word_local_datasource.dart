import 'package:sqflite/sqflite.dart';
import 'package:talktalk/core/database/app_database.dart';
import 'package:talktalk/features/vocabulary/data/models/word_model.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_category.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_entry.dart';

class WordLocalDataSource {
  WordLocalDataSource(this._db);

  final Database _db;

  Future<List<WordEntry>> getWords({
    String query = '',
    WordCategory? category,
  }) async {
    final where = <String>[]; // conditions
    final args = <Object?>[]; // values for them

    final trimmed = query.trim();
    if (trimmed.isNotEmpty) {
      where.add(
        '(${WordsTable.term} LIKE ? OR ${WordsTable.definition} LIKE ?)',
      );
      args.addAll(['%$trimmed%', '%$trimmed%']);
    }
    if (category != null) {
      where.add('${WordsTable.category} = ?');
      args.add(category.name);
    }

    final rows = await _db.query(
      WordsTable.name,
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args,
      orderBy: '${WordsTable.createdAt} DESC',
    );
    return rows.map(WordModel.fromMap).toList();
  }

  /// Words whose review time has come, the most overdue first.
  Future<List<WordEntry>> getDueWords(DateTime now) async {
    final rows = await _db.query(
      WordsTable.name,
      where: '${WordsTable.nextReviewAt} <= ?',
      whereArgs: [now.millisecondsSinceEpoch],
      orderBy: '${WordsTable.nextReviewAt} ASC',
    );
    return rows.map(WordModel.fromMap).toList();
  }

  Future<WordEntry> insert(WordEntry entry) async {
    final id = await _db.insert(WordsTable.name, WordModel.toMap(entry));
    return entry.copyWith(id: id);
  }

  Future<void> update(WordEntry entry) async {
    await _db.update(
      WordsTable.name,
      WordModel.toMap(entry),
      where: '${WordsTable.id} = ?',
      whereArgs: [entry.id],
    );
  }

  Future<void> delete(int id) async {
    await _db.delete(
      WordsTable.name,
      where: '${WordsTable.id} = ?',
      whereArgs: [id],
    );
  }
}
