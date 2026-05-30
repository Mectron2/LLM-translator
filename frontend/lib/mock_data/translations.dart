import 'package:frontend/models/translation.dart';

class MockData {
  static final List<TranslationHistory> translations = [
    TranslationHistory(
      sourceLanguage: 'Russian',
      targetLanguage: 'English',
      sourceText: 'Где находится вокзал?',
      targetText: 'Where is the train station?',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      isFavorite: false,
    ),
    TranslationHistory(
      sourceLanguage: 'English',
      targetLanguage: 'Russian',
      sourceText: 'Thank you very much!',
      targetText: 'Большое спасибо!',
      timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 6)),
      isFavorite: true,
    ),
    TranslationHistory(
      sourceLanguage: 'Russian',
      targetLanguage: 'English',
      sourceText: 'Сколько стоит этот билет?',
      targetText: 'How much does this ticket cost?',
      timestamp: DateTime.now().subtract(const Duration(days: 17)),
      isFavorite: false,
    ),
    TranslationHistory(
      sourceLanguage: 'Russian',
      targetLanguage: 'English',
      sourceText: 'Я забронировал номер в отеле.',
      targetText: 'I have booked a room at the hotel.',
      timestamp: DateTime.now().subtract(const Duration(days: 18)),
      isFavorite: false,
    ),
    TranslationHistory(
      sourceLanguage: 'English',
      targetLanguage: 'Spanish',
      sourceText: 'Where can I find a good restaurant?',
      targetText: '¿Dónde puedo encontrar un buen restaurante?',
      timestamp: DateTime.now().subtract(const Duration(days: 20)),
      isFavorite: true,
    ),
    TranslationHistory(
      sourceLanguage: 'French',
      targetLanguage: 'English',
      sourceText: 'Bonjour, comment allez-vous?',
      targetText: 'Hello, how are you?',
      timestamp: DateTime.now().subtract(const Duration(days: 25)),
      isFavorite: false,
    ),
  ];

  static final List<String> languages = [
    'English',
    'Russian',
    'Spanish',
    'French',
    'German',
    'Japanese',
    'Chinese',
    'Arabic',
  ];

  static final Map<String, String> currentTranslation = {
    'source': 'Russian',
    'target': 'English',
    'sourceText': 'Как мне добраться до ближайшей станции метро?',
    'targetText': 'How do I get to the nearest subway station?',
  };
}
