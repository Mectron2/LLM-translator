import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:frontend/models/language.dart';

class ApiService {
  static const String _baseUrl = 'http://localhost:9000';

  static Future<List<Language>> fetchLanguages() async {
    final response = await http.get(Uri.parse('$_baseUrl/languages'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final languages = (data['languages'] as List)
          .map((json) => Language.fromJson(json))
          .toList();
      return languages;
    } else {
      throw Exception('Failed to load languages');
    }
  }

  static Future<Map<String, String>> translate({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
    String? context,
  }) async {
    final body = <String, dynamic>{
      'source_text': text,
      'source_language': sourceLanguage,
      'target_language': targetLanguage,
    };
    if (context != null) {
      body['context'] = context;
    }

    final response = await http.post(
      Uri.parse('$_baseUrl/translate'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(body),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return {
        'translated_text': data['translated_text'] as String,
        'source_language': data['source_language'] as String,
        'target_language': data['target_language'] as String,
      };
    } else {
      final data = json.decode(response.body);
      throw Exception(data['detail'] ?? 'Translation failed');
    }
  }
}
