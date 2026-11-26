import 'package:talktalk/features/vocabulary/domain/entities/word_ai_data.dart';

sealed class AiResult {
  const AiResult();
}

final class AiSuccess extends AiResult {
  const AiSuccess(this.data);

  final WordAiData data;
}

final class AiFailure extends AiResult {
  const AiFailure(this.reason);

  final AiFailureReason reason;
}

enum AiFailureReason {
  noKey,
  offline,
  timeout,
  invalidKey,
  rateLimit,
  serverError,
  badResponse,
}
