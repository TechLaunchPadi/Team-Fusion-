import 'dart:convert';

import 'package:http/http.dart' as http;

class AIService {
  static Future<String> askQuestion(String question, String language) async {
    try {
      final response = await http.post(
        Uri.parse('https://api.anthropic.com/v1/messages'),
        headers: {
          'Content-Type': 'application/json',
          'anthropic-version': '2023-06-01',
        },
        body: jsonEncode({
          'model': 'claude-sonnet-4-20250514',
          'max_tokens': 1024,
          'messages': [
            {
              'role': 'user',
              'content':
                  '''You are a helpful fertility and women's health assistant. 
              Answer this question in ${_getLanguageName(language)} language: $question
              
              Be empathetic, informative, and culturally sensitive to Nigerian women.
              Keep answers concise and practical.''',
            },
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['content'][0]['text'];
      } else {
        return 'Sorry, I could not process your question. Please try again.';
      }
    } catch (e) {
      print('AI Service error: $e');
      return 'Error connecting to AI service. Please check your internet connection.';
    }
  }

  static String _getLanguageName(String code) {
    switch (code) {
      case 'en':
        return 'English';
      case 'ig':
        return 'Igbo';
      case 'yo':
        return 'Yoruba';
      case 'ha':
        return 'Hausa';
      default:
        return 'English';
    }
  }
}
