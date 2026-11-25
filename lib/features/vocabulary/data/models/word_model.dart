import 'package:talktalk/core/database/app_database.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_category.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_entry.dart';

abstract final class WordModel {
  static Map<String, Object?> toMap(WordEntry entry) {
    return {
      WordsTable.id: entry.id,
      WordsTable.term: entry.term,
      WordsTable.definition: entry.definition,
      WordsTable.contextSentence: entry.contextSentence,
      WordsTable.category: entry.category.name,
      WordsTable.clozeSentence: entry.clozeSentence,
      WordsTable.repetitionLevel: entry.repetitionLevel,
      WordsTable.nextReviewAt: entry.nextReviewAt.millisecondsSinceEpoch,
      WordsTable.createdAt: entry.createdAt.millisecondsSinceEpoch,
      WordsTable.isFavorite: entry.isFavorite ? 1 : 0,
    };
  }

  static WordEntry fromMap(Map<String, Object?> map) {
    return WordEntry(
      id: map[WordsTable.id] as int,
      term: map[WordsTable.term] as String,
      definition: map[WordsTable.definition] as String?,
      contextSentence: map[WordsTable.contextSentence] as String?,
      category: WordCategory.values.byName(map[WordsTable.category] as String),
      clozeSentence: map[WordsTable.clozeSentence] as String?,
      repetitionLevel: map[WordsTable.repetitionLevel] as int,
      nextReviewAt: DateTime.fromMillisecondsSinceEpoch(
        map[WordsTable.nextReviewAt] as int,
      ),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map[WordsTable.createdAt] as int,
      ),
      isFavorite: map[WordsTable.isFavorite] == 1,
    );
  }
}
