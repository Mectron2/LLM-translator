import 'package:flutter/material.dart';
import 'package:frontend/mock_data/translations.dart';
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
  String _sourceLang = 'Russian';
  String _targetLang = 'English';
  String _sourceText = MockData.currentTranslation['sourceText']!;
  final String _targetText = MockData.currentTranslation['targetText']!;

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
                      onTap: () {},
                    ),
                    const SizedBox(height: 20),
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
