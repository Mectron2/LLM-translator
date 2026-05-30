import 'package:flutter/material.dart';
import 'package:frontend/models/language.dart';
import 'package:frontend/models/translation.dart';
import 'package:frontend/services/api_service.dart';
import 'package:frontend/widgets/language_selector.dart';
import 'package:frontend/widgets/translate_input.dart';
import 'package:frontend/widgets/translate_button.dart';
import 'package:frontend/widgets/translation_result.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<TranslationHistory>? onTranslationComplete;

  const HomeScreen({super.key, this.onTranslationComplete});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Language> _languages = [];
  Language? _sourceLang;
  Language? _targetLang;
  String _sourceText = '';
  String _targetText = '';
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
      final russianLang = languages.firstWhere(
        (l) => l.code == 'ru',
        orElse: () => languages.first,
      );
      setState(() {
        _languages = languages.where((l) => l.code != 'auto').toList();
        _sourceLang = russianLang;
        _targetLang = englishLang;
      });
    } catch (e) {
      setState(() => _error = 'Failed to load languages');
    }
  }

  Future<void> _translate() async {
    if (_sourceText.trim().isEmpty || _sourceLang == null || _targetLang == null) {
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await ApiService.translate(
        text: _sourceText,
        sourceLanguage: _sourceLang!.code,
        targetLanguage: _targetLang!.code,
      );
      setState(() {
        _targetText = result['translated_text']!;
        _isLoading = false;
      });

      widget.onTranslationComplete?.call(TranslationHistory(
        sourceLanguage: _sourceLang!.name,
        targetLanguage: _targetLang!.name,
        sourceText: _sourceText,
        targetText: _targetText,
        timestamp: DateTime.now(),
      ));
    } catch (e) {
      setState(() {
        _error = e.toString();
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
            const SizedBox(height: 16),
            _buildLanguageRow(),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    _buildInputCard(),
                    const SizedBox(height: 20),
                    TranslateButton(
                      onTap: _isLoading ? null : _translate,
                    ),
                    const SizedBox(height: 20),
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
                            Icon(Icons.error_outline, color: Colors.red.shade400),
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
                      TranslationResult(
                        translatedText: _targetText,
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
                setState(() => _sourceLang = value);
              }
            },
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () {
              setState(() {
                final temp = _sourceLang;
                _sourceLang = _targetLang;
                _targetLang = temp;
              });
            },
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.swap_horiz_rounded,
                color: Color(0xFF2974FF),
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 12),
          LanguageSelector(
            label: 'Target',
            selectedLanguage: _targetLang,
            languages: _languages,
            onChanged: (value) {
              if (value != null) {
                setState(() => _targetLang = value);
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
          setState(() => _sourceText = text);
        },
      ),
    );
  }
}
