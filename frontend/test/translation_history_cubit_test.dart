import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/translation.dart';
import 'package:frontend/state/translation_history_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('adds translations newest first and toggles favorites', () async {
    SharedPreferences.setMockInitialValues({});
    final cubit = TranslationHistoryCubit();
    addTearDown(cubit.close);

    await cubit.addTranslation(_translation(id: 'first'));
    await cubit.addTranslation(_translation(id: 'second'));

    expect(cubit.state.map((translation) => translation.id), [
      'second',
      'first',
    ]);

    await cubit.toggleFavorite('first');

    expect(
      cubit.state
          .firstWhere((translation) => translation.id == 'first')
          .isFavorite,
      isTrue,
    );
  });

  test('loads saved translations from shared preferences', () async {
    final savedTranslation = _translation(isFavorite: true);
    SharedPreferences.setMockInitialValues({
      'translation_history': [jsonEncode(savedTranslation.toJson())],
    });
    final cubit = TranslationHistoryCubit();
    addTearDown(cubit.close);

    await cubit.load();

    expect(cubit.state, hasLength(1));
    expect(cubit.state.single.id, savedTranslation.id);
    expect(cubit.state.single.isFavorite, isTrue);
  });
}

TranslationHistory _translation({
  String id = 'translation-1',
  bool isFavorite = false,
}) {
  return TranslationHistory(
    id: id,
    sourceLanguage: 'English',
    targetLanguage: 'Spanish',
    sourceText: 'Hello',
    targetText: 'Hola',
    timestamp: DateTime(2026, 6, 9, 10),
    isFavorite: isFavorite,
  );
}
