import 'package:flutter/foundation.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_category.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_entry.dart';
import 'package:talktalk/features/vocabulary/domain/repositories/word_repository.dart';

class WordsProvider extends ChangeNotifier {
  WordsProvider(this._repository);

  final WordRepository _repository;

  List<WordEntry> _words = [];
  bool _isLoading = false;
  String _query = ''; // for search field
  WordCategory? _category;

  /// Getters

  List<WordEntry> get words => _words;
  bool get isLoading => _isLoading;
  String get query => _query;
  WordCategory? get category => _category;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    _words = await _repository.getWords(query: _query, category: _category);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> search(String query) async {
    _query = query;
    await load();
  }

  Future<void> selectCategory(WordCategory? category) async {
    _category = category;
    await load();
  }

  Future<void> addWord(WordEntry entry) async {
    final savedWord = await _repository.addWord(entry);

    _words = [savedWord, ..._words];
    notifyListeners();
  }

  Future<void> deleteWord(WordEntry entry) async {
    // Remove from the list first: a swiped card must leave the screen
    // immediately, before the database answers.
    _words = _words.where((w) => w.id != entry.id).toList();
    notifyListeners();

    await _repository.deleteWord(entry.id!);
  }

  Future<void> toggleFavorite(WordEntry entry) async {
    final updated = entry.copyWith(isFavorite: !entry.isFavorite);

    await _repository.updateWord(updated);

    _words = _words.map((w) => w.id == updated.id ? updated : w).toList();
    notifyListeners();
  }
}
