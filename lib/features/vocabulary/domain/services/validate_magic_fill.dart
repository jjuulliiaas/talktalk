import 'package:talktalk/features/vocabulary/domain/entities/ai_result.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_ai_data.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_category.dart';
import 'package:talktalk/features/vocabulary/domain/services/build_cloze.dart';

AiResult validateMagicFill({
  required String term,
  required String definition,
  required String contextSentence,
  required String category,
}) {
  const failure = AiFailure(AiFailureReason.badResponse);

  if (definition.trim().isEmpty) return failure;

  if (contextSentence.trim().isEmpty) return failure;

  final parsedCategory = WordCategory.tryParseLabel(category);
  if (parsedCategory == null) return failure;

  if (buildCloze(contextSentence, term) == null) return failure;

  return AiSuccess(
    WordAiData(
      definition: definition.trim(),
      contextSentence: contextSentence.trim(),
      category: parsedCategory,
    ),
  );
}
