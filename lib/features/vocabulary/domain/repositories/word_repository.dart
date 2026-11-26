import 'package:talktalk/features/vocabulary/domain/entities/ai_result.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_category.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_entry.dart';

abstract interface class WordRepository {
  Future<List<WordEntry>> getWords({String query = '', WordCategory? category});

  Future<List<WordEntry>> getDueWords(DateTime now);

  Future<WordEntry> addWord(WordEntry entry);

  Future<void> updateWord(WordEntry entry);

  Future<void> deleteWord(int id);

  Future<AiResult> magicFill(String term);
}
