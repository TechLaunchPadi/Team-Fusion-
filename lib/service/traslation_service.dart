import 'package:translator/translator.dart';

class TranslationService {
  static final GoogleTranslator _translator = GoogleTranslator();
  static final Map<String, Map<String, String>> _cache = {};

  static final Map<String, String> _pidginValues = {
    'Fertility Tracker': 'Fertility Tracker',
    'Select Your Language': 'Pick Ur Language',
    'English': 'English',
    'Igbo': 'Igbo',
    'Yoruba': 'Yoruba',
    'Hausa': 'Hausa',
    'Home': 'House',
    'Calendar': 'Kalenda',
    'Insights': 'Insights',
    'Settings': 'Settings',
    'AI Assistant': 'AI Helper',
    'Last Period Start': 'Last Period Start',
    'Average Cycle Length': 'Normal Cycle Length',
    'Period Duration': 'Period Longness',
    'Next Period': 'Next Period',
    'Fertile Window': 'Belle Window',
    'Ovulation Day': 'Egg Drop Day',
    'days': 'days',
    'Log Period': 'Log Period',
    'Symptoms': 'Signs',
    'Mood': 'How U Feel',
    'Notes': 'Notes',
    'Save': 'Save Am',
    'Cancel': 'Kancel',
    'Today': 'Today',
    'Cycle History': 'Cycle History',
    'Average Cycle': 'Average Cycle',
    'Welcome to Your Fertility Tracker': 'Welcome to Ur Fertility Tracker',
    'Track your cycle, predict ovulation, and understand your body better.':
        'Follow ur cycle, know wen egg go drop, and sabi ur body well well.',
    'Translating...': 'De Translate...',
    'Change Language': 'Change Language',
    'Period Days': 'Period Days',
    'Fertile Days': 'Belle Days', // High chance to get belle
    'Ovulation': 'Egg Drop',
    'Ask me anything about fertility...': 'Ask anything about fertility...',
    'Send': 'Send Am',
    'Thinking...': 'De Think...',
    'Suggested Questions': 'Questions wey u fit ask',
  };

  static Future<String> translate(String text, String targetLang) async {
    // 1. Check Cache
    final cacheKey = '${text}_$targetLang';
    if (_cache[targetLang]?.containsKey(text) == true) {
      return _cache[targetLang]![text]!;
    }

    // 2. Manual Pidgin Fallback
    if (targetLang == 'pcm') {
      // Direct lookup
      if (_pidginValues.containsKey(text)) {
        return _pidginValues[text]!;
      }
      // Case-insensitive lookup fallback (optional, simple version here)
      // Return original if not found in dictionary (graceful fallback)
      return text;
    }

    // 3. Google Translate API
    try {
      if (targetLang == 'en') {
        return text;
      }

      final translation = await _translator.translate(
        text,
        from: 'en',
        to: targetLang,
      );

      _cache[targetLang] ??= {};
      _cache[targetLang]![text] = translation.text;

      return translation.text;
    } catch (e) {
      print('Translation error: $e');
      return text; // Fallback to original text on error
    }
  }

  static Future<Map<String, String>> translateBatch(
    List<String> texts,
    String targetLang,
  ) async {
    final Map<String, String> results = {};

    for (final text in texts) {
      results[text] = await translate(text, targetLang);
    }

    return results;
  }
}
