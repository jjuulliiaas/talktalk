import 'dart:convert';

typedef MagicFillFields = ({
  String definition,
  String contextSentence,
  String category,
});

/// Extracts the Magic Fill fields from a raw Gemini `generateContent`
/// response body. Returns `null` if the body has an unexpected shape.
MagicFillFields? parseMagicFillResponse(String body) {
  final text = _extractModelText(body);
  if (text == null) return null;

  final fields = _tryDecode(text);
  if (fields is! Map<String, dynamic>) return null;

  final definition = fields['definition'];
  final contextSentence = fields['contextSentence'];
  final category = fields['category'];
  if (definition is! String ||
      contextSentence is! String ||
      category is! String) {
    return null;
  }

  return (
    definition: definition,
    contextSentence: contextSentence,
    category: category,
  );
}

/// Gemini puts the model output in `candidates[0].content.parts[0].text`.
String? _extractModelText(String body) {
  final response = _tryDecode(body);
  if (response is! Map<String, dynamic>) return null;

  final candidates = response['candidates'];
  if (candidates is! List<dynamic> || candidates.isEmpty) return null;

  final candidate = candidates.first;
  if (candidate is! Map<String, dynamic>) return null;

  final content = candidate['content'];
  if (content is! Map<String, dynamic>) return null;

  final parts = content['parts'];
  if (parts is! List<dynamic> || parts.isEmpty) return null;

  final part = parts.first;
  if (part is! Map<String, dynamic>) return null;

  final text = part['text'];
  return text is String ? text : null;
}

Object? _tryDecode(String source) {
  try {
    return jsonDecode(source);
  } on FormatException {
    return null;
  }
}
