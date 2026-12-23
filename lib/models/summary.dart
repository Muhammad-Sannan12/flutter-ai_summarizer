import 'dart:convert';

/// A summary stored locally in NoteAI.
class Summary {
  final int? id;
  final String title;
  final String originalText;
  final String summaryText;
  final List<String> keyPoints;
  final String summaryLength;
  final String language;
  final DateTime createdAt;
  final bool isFavorite;

  const Summary({
    this.id,
    required this.title,
    required this.originalText,
    required this.summaryText,
    required this.keyPoints,
    required this.summaryLength,
    this.language = 'English',
    required this.createdAt,
    this.isFavorite = false,
  });

  factory Summary.fromMap(Map<String, Object?> map) {
    return Summary(
      id: map['id'] as int?,
      title: map['title'] as String? ?? 'Untitled Summary',
      originalText: map['originalText'] as String? ?? '',
      summaryText: map['summaryText'] as String? ?? '',
      keyPoints: _decodeKeyPoints(map['keyPoints']),
      summaryLength: map['summaryLength'] as String? ?? 'Medium',
      language: map['language'] as String? ?? 'English',
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      isFavorite: map['isFavorite'] is bool
          ? map['isFavorite'] as bool
          : (map['isFavorite'] as int? ?? 0) == 1,
    );
  }

  static List<String> _decodeKeyPoints(Object? rawValue) {
    if (rawValue == null) return const [];

    Object? decoded = rawValue;
    if (rawValue is String) {
      if (rawValue.trim().isEmpty) return const [];
      try {
        decoded = jsonDecode(rawValue);
      } on FormatException {
        return const [];
      }
    }

    if (decoded is! List) return const [];
    return decoded.whereType<String>().toList(growable: false);
  }

  Map<String, Object?> toMap() {
    final map = <String, Object?>{
      'title': title,
      'originalText': originalText,
      'summaryText': summaryText,
      'keyPoints': jsonEncode(keyPoints),
      'summaryLength': summaryLength,
      'language': language,
      'createdAt': createdAt.toIso8601String(),
      'isFavorite': isFavorite ? 1 : 0,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  Summary copyWith({int? id, bool? isFavorite}) => Summary(
        id: id ?? this.id,
        title: title,
        originalText: originalText,
        summaryText: summaryText,
        keyPoints: keyPoints,
        summaryLength: summaryLength,
        language: language,
        createdAt: createdAt,
        isFavorite: isFavorite ?? this.isFavorite,
      );

  int get originalWordCount => _wordCount(originalText);
  int get summaryWordCount => _wordCount(summaryText);
  String get summary => summaryText;

  static int _wordCount(String text) => text.trim().isEmpty
      ? 0
      : text.trim().split(RegExp(r'\s+')).length;
}
