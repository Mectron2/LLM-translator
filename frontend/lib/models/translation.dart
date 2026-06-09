class TranslationHistory {
  final String id;
  final String sourceLanguage;
  final String targetLanguage;
  final String sourceText;
  final String targetText;
  final DateTime timestamp;
  final bool isFavorite;

  TranslationHistory({
    String? id,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.sourceText,
    required this.targetText,
    required this.timestamp,
    this.isFavorite = false,
  }) : id =
           id ??
           '${timestamp.microsecondsSinceEpoch}-${sourceText.hashCode}-${targetText.hashCode}';

  TranslationHistory copyWith({
    String? id,
    String? sourceLanguage,
    String? targetLanguage,
    String? sourceText,
    String? targetText,
    DateTime? timestamp,
    bool? isFavorite,
  }) {
    return TranslationHistory(
      id: id ?? this.id,
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      sourceText: sourceText ?? this.sourceText,
      targetText: targetText ?? this.targetText,
      timestamp: timestamp ?? this.timestamp,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sourceLanguage': sourceLanguage,
      'targetLanguage': targetLanguage,
      'sourceText': sourceText,
      'targetText': targetText,
      'timestamp': timestamp.toIso8601String(),
      'isFavorite': isFavorite,
    };
  }

  factory TranslationHistory.fromJson(Map<String, dynamic> json) {
    return TranslationHistory(
      id: json['id'] as String?,
      sourceLanguage: json['sourceLanguage'] as String,
      targetLanguage: json['targetLanguage'] as String,
      sourceText: json['sourceText'] as String,
      targetText: json['targetText'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }
}
