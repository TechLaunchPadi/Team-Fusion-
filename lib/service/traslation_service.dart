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
    'hi': 'Howfa',
    'Hi': 'Howfa',
    'Current Cycle': 'Cycle Wey De Run',
    'Cycle Predictions': 'Cycle Predictions',
    'Quick Actions': 'Quick Actions',
    'Voice': 'Voice',
    'Gender Timing': 'Gender Timing',
    'Girl Days': 'Girl Pikin Days',
    'Boy Days': 'Boy Pikin Days',
    'View Calendar': 'See Kalenda',
    'View All': 'See All',
    'Recent Activity': 'Ting wey u do recently',
    'Profile/Setting': 'Settings for App',
    'Account': 'My Account',
    'Notifications': 'Alerts',
    'Language': 'Language wey u de tok',
    'Privacy & Security': 'Privacy and Secret',
    'App version': 'App version',
    'Logout': 'Commot',
    'Delete account': 'Delete account',
    'Are you sure you want to delete your account?':
        'U sure say u wan delete ur account?',
    'This action cannot be undone': 'U no go fit reverse am o',
    'Delete': 'Delete Am',
    'Dashboard': 'Dashboard',
    'Profile': 'Profile',
    'day': 'day',
    'Day': 'Day',
    'Expected arrival': 'Expected to land',
    'High conception chance': 'High chance to get belle',
    '3 days before ovulation': '3 days before egg drop',
    'Ovulation day +1': 'Egg drop day and after',
    'Based on Shettles Method • Not scientifically guaranteed':
        'Based on Shettles Method • No be 100% sure',
    'No recent activity': 'Nothing happen recently',
    'Normal Day': 'Normal Day',
    'No significant events predicted': 'Nothing special today',
    'Highest chance of conception today': 'Best time to get belle today',
    'Girl Conception Window': 'Girl Pikin Window',
    '2-4 days before ovulation': '2-4 days before egg drop',
    'Boy Conception Window': 'Boy Pikin Window',
    'Day of or after ovulation': 'Day wen egg drop or after',
    'Period Day': 'Period Day',
    'Menstruation phase': 'Flowing time',
    'High chance of conception': 'Good time to get belle',
    'Log Symptoms': 'Log how body dey do u',
    'Start Date': 'Wen e start',
    'Select Symptoms': 'Pick how u dey feel',
    'symptoms selected': 'wey u pick',
    'Symptoms logged successfully': 'We don save ur signs well well',
    'Log Mood': 'Log how u dey feel',
    'Date': 'Date',
    'How are you feeling today?': 'How body today?',
    'Recent Moods': 'Feelings wey u get recently',
    'Moods logged successfully': 'Feelings saved well well',
    'No moods logged recently': 'U neva log any feelings recently',
    'Acne': 'Pimple',
    'Fatigue': 'Body weak',
    'Backache': 'Back dey pain',
    'Cramps': 'Belle dey bite',
    'Headache': 'Head dey pain',
    'Bloating': 'Belle don swell',
    'Tenderness': 'Body dey soft',
    'Nausea': 'Wan vomit',
    'Spotting': 'Small blood',
    'Mood Swings': 'Up and down feelings',
    'Happy': 'Hapi',
    'Sad': 'Sad',
    'Anxious': 'Fear de catch me',
    'Energetic': 'Body strong',
    'Calm': 'Jeje',
    'Irritable': 'Vex de catch me',
    'Neutral': 'Normal',
    'Save Log': 'Save am',
    'Log Period': 'Log ur flow',
    'End Date (Optional)': 'Wen e end (if u wan put am)',
    'Select end date': 'Pick wen e end',
    'Flow Intensity': 'How e flow reach',
    'Light': 'Small e flow',
    'Medium': 'Normal e flow',
    'Heavy': 'E flow well well',
    'Notes (Optional)': 'Notes (if u wan put am)',
    'Add any symptoms or notes...': 'Put how ur body dey do u or anything...',
    'Previous Periods': 'Ur last flows',
    'Ongoing': 'E still dey flow',
    'No logs yet': 'U neva log any flow yet',
    'Your Cycle Details': 'How ur cycle dey flow',
    'Last Menstrual Period (LMP)': 'Wen ur last flow start',
    'When did your last period start?': 'Wen ur flow start for last time?',
    'How many days typically pass between periods?':
        'How many days between one flow and another?',
    'Enter cycle length (days)': 'Put how many days (days)',
    'Period Length': 'How many days u dey flow',
    'How many days does your period usually last?':
        'How many days ur flow dey stay?',
    'Enter period length (days)': 'Put how many days (days)',
    'Irregular Cycle?': 'Ur flow dey change change?',
    'My cycle length varies significantly month-to-month.':
        'My cycle no dey stay one place every month.',
    'Continue': 'Go front',
    'Logged Symptoms': 'U log signs',
    'Logged Mood': 'U log how u feel',
    'Voice Note': 'Voice note wey u record',
    'Logged Period': 'U log ur flow',
    'Pidgin': 'Pidgin',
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

  static Future<List<String>> translateBatch(
    List<String> texts,
    String targetLang,
  ) async {
    final List<String> results = [];

    for (final text in texts) {
      results.add(await translate(text, targetLang));
    }

    return results;
  }
}
