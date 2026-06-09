import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/translation.dart';

void main() {
  test('serializes and deserializes translation history', () {
    final translation = TranslationHistory(
      id: 'translation-1',
      sourceLanguage: 'English',
      targetLanguage: 'Spanish',
      sourceText: 'Hello',
      targetText: 'Hola',
      timestamp: DateTime(2026, 6, 9, 10),
      isFavorite: true,
    );

    final restored = TranslationHistory.fromJson(translation.toJson());

    expect(restored.id, translation.id);
    expect(restored.sourceText, translation.sourceText);
    expect(restored.targetText, translation.targetText);
    expect(restored.timestamp, translation.timestamp);
    expect(restored.isFavorite, isTrue);
  });

  test('copyWith keeps existing fields and updates requested values', () {
    final translation = TranslationHistory(
      id: 'translation-1',
      sourceLanguage: 'English',
      targetLanguage: 'Spanish',
      sourceText: 'Hello',
      targetText: 'Hola',
      timestamp: DateTime(2026, 6, 9, 10),
    );

    final favorite = translation.copyWith(isFavorite: true);

    expect(favorite.id, translation.id);
    expect(favorite.sourceText, translation.sourceText);
    expect(favorite.isFavorite, isTrue);
  });
}
