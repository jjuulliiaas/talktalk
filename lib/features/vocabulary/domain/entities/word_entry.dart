import 'package:talktalk/features/vocabulary/domain/entities/word_category.dart';

const int kMaxRepetitionLevel = 3;

class WordEntry {
  const WordEntry({
    this.id,
    required this.term,
    this.definition,
    this.contextSentence,
    this.clozeSentence,
    this.category = WordCategory.general,
    this.repetitionLevel = 0,
    required this.nextReviewAt,
    required this.createdAt,
    this.isFavorite = false,
  });

  final int? id;
  final String term;
  final String? definition;
  final String? contextSentence;
  final String? clozeSentence;
  final WordCategory category;
  final int repetitionLevel;
  final DateTime nextReviewAt;
  final DateTime createdAt;
  final bool isFavorite;

  bool get needsDefinition => definition == null;
  bool get hasCloze => clozeSentence != null;
  bool get isMastered => repetitionLevel == kMaxRepetitionLevel;

  WordEntry copyWith({
    int? id,
    String? term,
    String? definition,
    String? contextSentence,
    String? clozeSentence,
    WordCategory? category,
    int? repetitionLevel,
    DateTime? nextReviewAt,
    DateTime? createdAt,
    bool? isFavorite,
  }) {
    return WordEntry(
      id: id ?? this.id,
      term: term ?? this.term,
      definition: definition ?? this.definition,
      contextSentence: contextSentence ?? this.contextSentence,
      clozeSentence: clozeSentence ?? this.clozeSentence,
      category: category ?? this.category,
      repetitionLevel: repetitionLevel ?? this.repetitionLevel,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
      createdAt: createdAt ?? this.createdAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
