import 'package:talktalk/features/vocabulary/domain/entities/word_category.dart';

class WordAiData {
  const WordAiData({
    required this.definition,
    required this.contextSentence,
    required this.category,
  });

  final String definition;
  final String contextSentence;
  final WordCategory category;
}
