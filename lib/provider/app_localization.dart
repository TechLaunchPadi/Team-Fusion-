import 'package:fertility_tracker/service/traslation_service.dart';
import 'package:flutter/material.dart';

class AppLocalizations extends ChangeNotifier {
  String _languageCode = 'en';
  Map<String, String> _translations = {};
  bool _isLoading = false;

  String get languageCode => _languageCode;
  bool get isLoading => _isLoading;

  final Map<String, String> _baseStrings = {
    'app_title': 'Fertility Tracker',
    'select_language': 'Select Your Language',
    'english': 'English',
    'igbo': 'Igbo',
    'yoruba': 'Yoruba',
    'hausa': 'Hausa',
    'home': 'Home',
    'calendar': 'Calendar',
    'insights': 'Insights',
    'settings': 'Settings',
    'ai_assistant': 'AI Assistant',
    'last_period': 'Last Period Start',
    'cycle_length': 'Average Cycle Length',
    'period_duration': 'Period Duration',
    'next_period': 'Next Period',
    'fertile_window': 'Fertile Window',
    'ovulation_day': 'Ovulation Day',
    'days': 'days',
    'log_period': 'Log Period',
    'symptoms': 'Symptoms',
    'mood': 'Mood',
    'notes': 'Notes',
    'save': 'Save',
    'cancel': 'Cancel',
    'today': 'Today',
    'cycle_history': 'Cycle History',
    'average_cycle': 'Average Cycle',
    'welcome': 'Welcome to Your Fertility Tracker',
    'track_message':
        'Track your cycle, predict ovulation, and understand your body better.',
    'translating': 'Translating...',
    'change_language': 'Change Language',
    'period_days': 'Period Days',
    'fertile_days': 'Fertile Days',
    'ovulation': 'Ovulation',
    'ask_question': 'Ask me anything about fertility...',
    'send': 'Send',
    'ai_thinking': 'Thinking...',
    'suggested_questions': 'Suggested Questions',
  };

  Future<void> changeLanguage(String newLanguageCode) async {
    if (_languageCode == newLanguageCode) return;

    _isLoading = true;
    notifyListeners();

    _languageCode = newLanguageCode;

    if (newLanguageCode == 'en') {
      _translations = Map<String, String>.from(_baseStrings);
    } else {
      _translations = await TranslationService.translateBatch(
        _baseStrings.values.toList(),
        newLanguageCode,
      );

      final translatedMap = <String, String>{};
      int i = 0;
      for (final key in _baseStrings.keys) {
        translatedMap[key] = _translations.values.elementAt(i);
        i++;
      }
      _translations = translatedMap;
    }

    _isLoading = false;
    notifyListeners();
  }

  String translate(String key) {
    if (_languageCode == 'en') {
      return _baseStrings[key] ?? key;
    }
    return _translations[key] ?? _baseStrings[key] ?? key;
  }

  Future<String> translateDynamic(String text) async {
    if (_languageCode == 'en') {
      return text;
    }
    return await TranslationService.translate(text, _languageCode);
  }
}
