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
    'hi': 'Hi',
    'current_cycle': 'Current Cycle',
    'cycle_predictions': 'Cycle Predictions',
    'quick_actions': 'Quick Actions',
    'voice': 'Voice',
    'gender_timing': 'Gender Timing',
    'girl_days': 'Girl Days',
    'boy_days': 'Boy Days',
    'view_calendar': 'View Calendar',
    'view_all': 'View All',
    'recent_activity': 'Recent Activity',
    'profile_settings': 'Profile/Setting',
    'account': 'Account',
    'notifications': 'Notifications',
    'language': 'Language',
    'privacy_security': 'Privacy & Security',
    'app_version': 'App version',
    'logout': 'Logout',
    'delete_account': 'Delete account',
    'delete_confirm': 'Are you sure you want to delete your account?',
    'delete_warning': 'This action cannot be undone',
    'delete': 'Delete',
    'dashboard': 'Dashboard',
    'profile': 'Profile',
    'expected_arrival': 'Expected arrival',
    'conception_chance': 'High conception chance',
    '3_days_ovulation': '3 days before ovulation',
    'ovulation_day_plus_1': 'Ovulation day +1',
    'shettles_disclaimer':
        'Based on Shettles Method • Not scientifically guaranteed',
    'no_recent_activity': 'No recent activity',
    'calendar_title': 'Calendar',
    'normal_day': 'Normal Day',
    'normal_day_desc': 'No significant events predicted',
    'ovulation_day_desc': 'Highest chance of conception today',
    'girl_window': 'Girl Conception Window',
    'girl_window_desc': '2-4 days before ovulation',
    'boy_window': 'Boy Conception Window',
    'boy_window_desc': 'Day of or after ovulation',
    'period_day': 'Period Day',
    'period_day_desc': 'Menstruation phase',
    'fertile_window_desc': 'High chance of conception',
    'add_symptoms': 'Add any symptoms...',
    'add_mood': 'Add any Mood...',
    'log_symptoms': 'Log Symptoms',
    'start_date': 'Start Date',
    'select_symptoms': 'Select Symptoms',
    'symptoms_selected': 'symptoms selected',
    'symptoms_logged': 'Symptoms logged successfully',
    'log_mood': 'Log Mood',
    'date': 'Date',
    'how_feeling': 'How are you feeling today?',
    'recent_moods': 'Recent Moods',
    'moods_logged': 'Moods logged successfully',
    'no_moods_logged': 'No moods logged recently',
    'acne': 'Acne',
    'fatigue': 'Fatigue',
    'backache': 'Backache',
    'cramps': 'Cramps',
    'headache': 'Headache',
    'bloating': 'Bloating',
    'tenderness': 'Tenderness',
    'nausea': 'Nausea',
    'spotting': 'Spotting',
    'mood_swings': 'Mood Swings',
    'happy': 'Happy',
    'sad': 'Sad',
    'anxious': 'Anxious',
    'energetic': 'Energetic',
    'calm': 'Calm',
    'irritable': 'Irritable',
    'neutral': 'Neutral',
    'save_log': 'Save Log',
    'log_period': 'Log Period',
    'end_date_optional': 'End Date (Optional)',
    'select_end_date': 'Select end date',
    'flow_intensity': 'Flow Intensity',
    'intensity_spotting': 'Spotting',
    'light': 'Light',
    'medium': 'Medium',
    'heavy': 'Heavy',
    'notes_optional': 'Notes (Optional)',
    'add_notes_hint': 'Add any symptoms or notes...',
    'previous_periods': 'Previous Periods',
    'ongoing': 'Ongoing',
    'no_logs_yet': 'No logs yet',
    'your_cycle_details': 'Your Cycle Details',
    'lmp_label': 'Last Menstrual Period (LMP)',
    'lmp_question': 'When did your last period start?',
    'avg_cycle_label': 'Average Cycle Length',
    'avg_cycle_question': 'How many days typically pass between periods?',
    'cycle_length_hint': 'Enter cycle length (days)',
    'period_length_label': 'Period Length',
    'period_length_question': 'How many days does your period usually last?',
    'period_length_hint': 'Enter period length (days)',
    'irregular_cycle_label': 'Irregular Cycle?',
    'irregular_cycle_desc':
        'My cycle length varies significantly month-to-month.',
    'continue': 'Continue',
    'logs_saved': 'Logs saved successfully',
    'done': 'Done',
    'logged_symptoms': 'Logged Symptoms',
    'logged_mood': 'Logged Mood',
    'voice_note': 'Voice Note',
    'logged_period': 'Logged Period',
    'day_capital': 'Day',
    'Day': 'Day',
    'pidgin': 'Pidgin',
  };

  Future<void> changeLanguage(String newLanguageCode) async {
    if (_languageCode == newLanguageCode) return;

    _isLoading = true;
    notifyListeners();

    _languageCode = newLanguageCode;

    if (newLanguageCode == 'en') {
      _translations = Map<String, String>.from(_baseStrings);
    } else {
      final List<String> translatedValues =
          await TranslationService.translateBatch(
            _baseStrings.values.toList(),
            newLanguageCode,
          );

      final translatedMap = <String, String>{};
      final keys = _baseStrings.keys.toList();
      for (int i = 0; i < keys.length; i++) {
        translatedMap[keys[i]] = translatedValues[i];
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
