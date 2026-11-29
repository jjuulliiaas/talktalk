import 'package:flutter/foundation.dart';
import 'package:talktalk/features/vocabulary/domain/entities/ai_result.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_ai_data.dart';
import 'package:talktalk/features/vocabulary/domain/repositories/word_repository.dart';

/// Magic Fill state for one New Word sheet. Created with the sheet and
/// disposed when it closes, so closing the sheet cancels the request.
class MagicFillProvider extends ChangeNotifier {
  MagicFillProvider(this._repository);

  final WordRepository _repository;

  bool _isLoading = false;
  AiFailureReason? _failure;
  int _requestId = 0;

  bool get isLoading => _isLoading;
  AiFailureReason? get failure => _failure;

  /// Returns the data, or `null` if Magic Fill failed or was cancelled.
  Future<WordAiData?> fill(String term) async {
    final requestId = ++_requestId;
    _isLoading = true;
    _failure = null;
    notifyListeners();

    final result = await _repository.magicFill(term);

    // A newer request started, or the sheet was closed: ignore the answer.
    if (requestId != _requestId) return null;

    _isLoading = false;
    WordAiData? data;
    if (result is AiSuccess) data = result.data;
    if (result is AiFailure) _failure = result.reason;
    notifyListeners();
    return data;
  }

  @override
  void dispose() {
    _requestId++;
    super.dispose();
  }
}
