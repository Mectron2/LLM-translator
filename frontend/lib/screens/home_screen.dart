import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/models/language.dart';
import 'package:frontend/models/translation.dart';
import 'package:frontend/services/api_service.dart';
import 'package:frontend/state/translation_history_cubit.dart';
import 'package:frontend/widgets/language_selector.dart';
import 'package:frontend/widgets/translate_input.dart';
import 'package:frontend/widgets/translate_button.dart';
import 'package:frontend/widgets/translation_result.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Language> _languages = [];
  Language? _sourceLang;
  Language? _targetLang;
  String _sourceText = '';
  String _targetText = '';
  String? _currentTranslationId;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLanguages();
  }

  Future<void> _loadLanguages() async {
    try {
      final languages = await ApiService.fetchLanguages();
      final autoLang = languages.firstWhere(
        (l) => l.code == 'auto',
        orElse: () => languages.first,
      );
      final englishLang = languages.firstWhere(
        (l) => l.code == 'en',
        orElse: () => languages.last,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _languages = languages;
        _sourceLang = autoLang;
        _targetLang = englishLang;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _error = 'Failed to load languages');
    }
  }

  Future<void> _translate() async {
    if (_sourceText.trim().isEmpty ||
        _sourceLang == null ||
        _targetLang == null) {
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    final historyCubit = context.read<TranslationHistoryCubit>();

    try {
      final result = await ApiService.translate(
        text: _sourceText,
        sourceLanguage: _sourceLang!.code,
        targetLanguage: _targetLang!.code,
      );
      final translation = TranslationHistory(
        sourceLanguage: _sourceLang!.name,
        targetLanguage: _targetLang!.name,
        sourceText: _sourceText,
        targetText: result['translated_text']!,
        timestamp: DateTime.now(),
      );

      await historyCubit.addTranslation(translation);

      if (!mounted) {
        return;
      }
      setState(() {
        _targetText = translation.targetText;
        _currentTranslationId = translation.id;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            const SizedBox(height: 12),
            _buildLanguageRow(),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    _buildInputCard(),
                    const SizedBox(height: 16),
                    TranslateButton(
                      onTap: _isLoading || _sourceText.trim().isEmpty
                          ? null
                          : _translate,
                    ),
                    const SizedBox(height: 16),
                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(
                          color: Color(0xFF2974FF),
                        ),
                      )
                    else if (_error != null)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: Colors.red.shade400,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _error!,
                                style: TextStyle(color: Colors.red.shade700),
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (_targetText.isNotEmpty)
                      BlocBuilder<
                        TranslationHistoryCubit,
                        List<TranslationHistory>
                      >(
                        builder: (context, translations) {
                          TranslationHistory? currentTranslation;
                          for (final translation in translations) {
                            if (translation.id == _currentTranslationId) {
                              currentTranslation = translation;
                              break;
                            }
                          }

                          final currentTranslationId = currentTranslation?.id;

                          return TranslationResult(
                            translatedText: _targetText,
                            isFavorite: currentTranslation?.isFavorite ?? false,
                            onToggleFavorite: currentTranslationId == null
                                ? null
                                : () => context
                                      .read<TranslationHistoryCubit>()
                                      .toggleFavorite(currentTranslationId),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: Color(0xFF2974FF),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Translator',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          const Spacer(),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.diamond_outlined,
              size: 20,
              color: Color(0xFF2974FF),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageRow() {
    final targetLanguages = _languages
        .where((language) => language.code != 'auto')
        .toList();
    final canSwap = _sourceLang != null && _sourceLang!.code != 'auto';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          LanguageSelector(
            label: 'Source',
            selectedLanguage: _sourceLang,
            languages: _languages,
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _sourceLang = value;
                  _targetText = '';
                  _currentTranslationId = null;
                });
              }
            },
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: canSwap
                ? () {
                    setState(() {
                      final temp = _sourceLang;
                      _sourceLang = _targetLang;
                      _targetLang = temp;
                      _targetText = '';
                      _currentTranslationId = null;
                    });
                  }
                : null,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: canSwap
                    ? Colors.blue.withValues(alpha: 0.08)
                    : Colors.grey.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.swap_horiz_rounded,
                color: canSwap ? const Color(0xFF2974FF) : Colors.grey,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 12),
          LanguageSelector(
            label: 'Target',
            selectedLanguage: _targetLang,
            languages: targetLanguages,
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _targetLang = value;
                  _targetText = '';
                  _currentTranslationId = null;
                });
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInputCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TranslateInput(
        hintText: 'Enter text to translate...',
        currentText: _sourceText,
        maxLength: 500,
        onChanged: (text) {
          setState(() {
            _sourceText = text;
            _targetText = '';
            _currentTranslationId = null;
          });
        },
      ),
    );
  }
}
