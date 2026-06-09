import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/models/translation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TranslationHistoryCubit extends Cubit<List<TranslationHistory>> {
  TranslationHistoryCubit({SharedPreferences? preferences})
    : _preferences = preferences,
      super(const []);

  static const _storageKey = 'translation_history';
  SharedPreferences? _preferences;

  Future<void> load() async {
    final preferences = await _getPreferences();
    final rawItems = preferences.getStringList(_storageKey) ?? const [];

    final translations = rawItems
        .map((item) => TranslationHistory.fromJson(jsonDecode(item)))
        .toList();

    emit(translations);
  }

  Future<void> addTranslation(TranslationHistory translation) async {
    emit([translation, ...state]);
    await _save();
  }

  Future<void> toggleFavorite(String id) async {
    final translations = state.map((translation) {
      if (translation.id != id) {
        return translation;
      }
      return translation.copyWith(isFavorite: !translation.isFavorite);
    }).toList();

    emit(translations);
    await _save();
  }

  Future<void> deleteTranslation(String id) async {
    emit(state.where((translation) => translation.id != id).toList());
    await _save();
  }

  Future<void> clearHistory() async {
    emit(const []);
    await _save();
  }

  Future<void> _save() async {
    final preferences = await _getPreferences();
    final rawItems = state
        .map((translation) => jsonEncode(translation.toJson()))
        .toList();
    await preferences.setStringList(_storageKey, rawItems);
  }

  Future<SharedPreferences> _getPreferences() async {
    final existing = _preferences;
    if (existing != null) {
      return existing;
    }

    final preferences = await SharedPreferences.getInstance();
    _preferences = preferences;
    return preferences;
  }
}
