/// Replaces every whole-word occurrence of [term] in [sentence] with `[___]`.
///
/// Returns `null` when the term is not in the sentence as a whole word
/// (e.g. a different word form like "deprecated" for "deprecate").
String? buildCloze(String sentence, String term) {
  final trimmedTerm = term.trim();
  if (trimmedTerm.isEmpty) return null;

  final pattern = RegExp(
    '(?<!\\w)${RegExp.escape(trimmedTerm)}(?!\\w)',
    caseSensitive: false,
  );
  if (!pattern.hasMatch(sentence)) return null;

  return sentence.replaceAll(pattern, '[___]');
}
