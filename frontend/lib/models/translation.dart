class TranslationHistory {
  final String sourceLanguage;
  final String targetLanguage;
  final String sourceText;
  final String targetText;
  final DateTime timestamp;
  final bool isFavorite;

  TranslationHistory({
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.sourceText,
    required this.targetText,
    required this.timestamp,
    this.isFavorite = false,
  });
}
