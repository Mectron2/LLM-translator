import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/translation.dart';
import 'package:frontend/screens/history_screen.dart';
import 'package:frontend/state/translation_history_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('history shows empty state', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final cubit = TranslationHistoryCubit();

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(value: cubit, child: const HistoryScreen()),
      ),
    );

    expect(find.text('No translations yet'), findsOneWidget);
    await cubit.close();
  });

  testWidgets('history shows translations and toggles favorites', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final cubit = TranslationHistoryCubit();
    await cubit.addTranslation(_translation());

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(value: cubit, child: const HistoryScreen()),
      ),
    );

    expect(find.text('Hello'), findsOneWidget);
    expect(find.text('Hola'), findsOneWidget);
    expect(find.byIcon(Icons.star_border_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.star_border_rounded));
    await tester.pump();

    expect(cubit.state.single.isFavorite, isTrue);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    await cubit.close();
  });

  testWidgets('favorites screen only shows favorite translations', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final cubit = TranslationHistoryCubit();
    await cubit.addTranslation(_translation(id: 'normal'));
    await cubit.addTranslation(
      _translation(id: 'favorite').copyWith(
        sourceText: 'Good night',
        targetText: 'Buenas noches',
        isFavorite: true,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const HistoryScreen(favoritesOnly: true),
        ),
      ),
    );

    expect(find.text('Good night'), findsOneWidget);
    expect(find.text('Hello'), findsNothing);
    await cubit.close();
  });
}

TranslationHistory _translation({String id = 'translation-1'}) {
  return TranslationHistory(
    id: id,
    sourceLanguage: 'English',
    targetLanguage: 'Spanish',
    sourceText: 'Hello',
    targetText: 'Hola',
    timestamp: DateTime(2026, 6, 9, 10),
  );
}
