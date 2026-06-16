import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  String translate(String key) => _localizedStrings[key] ?? key;

  Map<String, String> get _localizedStrings {
    if (locale.languageCode == 'ne') {
      return {
        'app_name': 'Get Up',
        'alarms': 'अलार्महरू',
        'quiz': 'प्रश्नोत्तरी',
        'tasks': 'कार्यहरू',
        'profile': 'प्रोफाइल',
        'set_alarm': 'अलार्म सेट गर्नुहोस्',
        'no_alarms': 'कुनै अलार्म छैन',
        'add_alarm': 'नयाँ अलार्म',
        'alarm_label': 'अलार्म लेबल',
        'repeat': 'दोहोर्याउनुहोस्',
        'ringtone': 'रिङ्टोन',
        'save_alarm': 'अलार्म सेभ गर्नुहोस्',
        'choose_quiz': 'प्रश्नोत्तरी छान्नुहोस्',
        'biblical_quiz': 'बाइबलीय प्रश्नोत्तरी',
        'secular_quiz': 'सामान्य प्रश्नोत्तरी',
        'easy': 'सजिलो',
        'medium': 'मध्यम',
        'hard': 'कठिन',
        'correct_3_of_5': 'अलार्म बन्द गर्न ५ मध्ये ३ सहि जवाफ दिनुहोस्',
        'language': 'भाषा',
        'done': 'समाप्त',
        'try_again': 'पुनः प्रयास गर्नुहोस्',
        'question': 'प्रश्न',
        'of': 'मध्ये',
        'no_tasks': 'कुनै कार्य छैन',
        'add_task': 'कार्य थप्नुहोस्',
        'task_title': 'कार्य शीर्षक',
        'add_reminder': 'रिमाइन्डर थप्नुहोस्',
        'add': 'थप्नुहोस्',
        'cancel': 'रद्द गर्नुहोस्',
        'save': 'सुरक्षित गर्नुहोस्',
        'my_alarms': 'मेरा अलार्महरू',
        'tap_add_alarm': '+ थिचेर पहिलो अलार्म बनाउनुहोस्',
        'complete_quiz_stop_alarm': 'अलार्म बन्द गर्न प्रश्नोत्तरी पूरा गर्नुहोस्',
        'stop_alarm': 'अलार्म बन्द गर्नुहोस्',
        'snooze_5_min': '५ मिनेट स्नुज',
        'once': 'एक पटक',
        'custom_ringtone': 'आफ्नो रिङ्टोन',
        'add_your_ringtone': 'आफ्नो रिङ्टोन थप्नुहोस्',
        'preview_ringtone': 'रिङ्टोन सुन्नुहोस्',
        'no_ringtone_selected': 'रिङ्टोन छानिएको छैन।',
        'preview_failed': 'यो रिङ्टोन सुन्न सकिएन।',
        'alarm_set_success': 'अलार्म सफलतापूर्वक सेट भयो!',
        'classic_alarm': 'क्लासिक अलार्म',
        'gentle_wake': 'नरम उठाइ',
        'morning_birds': 'बिहानी चराहरू',
        'quiz_settings': 'प्रश्नोत्तरी सेटिङ',
        'choose_quiz_type': 'प्रश्नोत्तरी प्रकार छान्नुहोस्',
        'quiz_type_help': 'यसले अलार्म बन्द गर्न सोधिने प्रश्नहरू तय गर्छ।',
        'christian_biblical_quiz': 'ईसाई बाइबलीय प्रश्नोत्तरी',
        'biblical_quiz_help': 'बाइबल र ईसाई शिक्षाबाट प्रश्नहरू',
        'secular_quiz_help': 'सामान्य ज्ञानका प्रश्नहरू',
        'difficulty_level': 'कठिनाइ स्तर',
        'easy_help': 'सरल प्रश्नहरू',
        'medium_help': 'मध्यम चुनौती',
        'hard_help': 'कडा प्रश्नहरू, साँच्चै उठाउने!',
        'choose_wisely': 'अलार्म बन्द गर्न ५ मध्ये ३ सहि उत्तर चाहिन्छ। सोचेर छान्नुहोस्!',
        'user': 'प्रयोगकर्ता',
        'quiz_type': 'प्रश्नोत्तरी प्रकार',
        'biblical': 'बाइबलीय',
        'secular': 'सामान्य',
        'difficulty': 'कठिनाइ',
        'tasks_reminders': 'कार्य र रिमाइन्डरहरू',
        'tap_add_task': '+ थिचेर कार्य वा रिमाइन्डर थप्नुहोस्',
        'quiz_preparing': 'प्रश्नोत्तरी तयार हुँदैछ...',
        'answer_to_stop_alarm': 'अलार्म बन्द गर्न उत्तर दिनुहोस्',
        'question_of': 'प्रश्न {current} / {total}',
        'see_results': 'नतिजा हेर्नुहोस्',
        'next_question': 'अर्को प्रश्न',
        'you_passed': 'तपाईं पास हुनुभयो!',
        'correct_count': '{correct}/५ सही',
        'great_work': 'धेरै राम्रो, {name}!',
        'need_3_correct': 'अलार्म बन्द गर्न कम्तीमा ५ मध्ये ३ सही चाहिन्छ।',
        'biblical_result_quote':
            'आज परमेश्वरको उपहार हो। हरेक नयाँ बिहान उहाँलाई महिमा दिने, बुद्धिमानी निर्णय गर्ने र प्रेमपूर्वक सेवा गर्ने अर्को अवसर हो। समय खेर नफाल्नुहोस्। प्रार्थना र वचनमार्फत उहाँको बुद्धि खोज्नुहोस्, र साना विश्वासयोग्य कामहरू पनि मूल्यवान छन् भन्ने सम्झनुहोस्।',
        'secular_result_quote':
            'नयाँ दिन भनेको बढ्ने, सिक्ने र लक्ष्यतर्फ अघि बढ्ने नयाँ मौका हो। आजका साना निर्णयहरूले भोलिको तपाईंलाई बनाउँछन्। पूर्ण हुनु पर्दैन, तर अघि बढ्नुहोस्। उद्देश्यसहित उठ्नुहोस् र आफ्नो उत्कृष्ट दिनुहोस्।',
      };
    }
    return {
      'app_name': 'Get Up',
      'alarms': 'Alarms',
      'quiz': 'Quiz',
      'tasks': 'Tasks',
      'profile': 'Profile',
      'set_alarm': 'Set Alarm',
      'no_alarms': 'No alarms set',
      'add_alarm': 'New Alarm',
      'alarm_label': 'Alarm Label',
      'repeat': 'Repeat',
      'ringtone': 'Ringtone',
      'save_alarm': 'Save Alarm',
      'choose_quiz': 'Choose Quiz Type',
      'biblical_quiz': 'Biblical Quiz',
      'secular_quiz': 'Secular Quiz',
      'easy': 'Easy',
      'medium': 'Medium',
      'hard': 'Hard',
      'correct_3_of_5': 'Answer 3/5 correctly to disable alarm',
      'language': 'Language',
      'done': 'Done',
      'try_again': 'Try Again',
      'question': 'Question',
      'of': 'of',
      'no_tasks': 'No tasks yet',
      'add_task': 'Add Task',
      'task_title': 'Task title',
      'add_reminder': 'Add reminder',
      'add': 'Add',
      'cancel': 'Cancel',
        'save': 'Save',
        'my_alarms': 'My Alarms',
        'tap_add_alarm': 'Tap + to create your first alarm',
        'complete_quiz_stop_alarm': 'Complete the quiz to stop the alarm',
        'stop_alarm': 'Stop Alarm',
        'snooze_5_min': 'Snooze 5 min',
        'once': 'Once',
        'custom_ringtone': 'Custom ringtone',
        'add_your_ringtone': 'Add your ringtone',
        'preview_ringtone': 'Preview ringtone',
        'no_ringtone_selected': 'No ringtone selected.',
        'preview_failed': 'Could not preview this ringtone.',
        'alarm_set_success': 'Alarm set successfully!',
        'classic_alarm': 'Classic Alarm',
        'gentle_wake': 'Gentle Wake',
        'morning_birds': 'Morning Birds',
        'quiz_settings': 'Quiz Settings',
        'choose_quiz_type': 'Choose Your Quiz Type',
        'quiz_type_help':
            'This determines the questions you will answer to disable your alarm.',
        'christian_biblical_quiz': 'Christian Biblical Quiz',
        'biblical_quiz_help': 'Questions from the Bible and Christian teachings',
        'secular_quiz_help': 'General knowledge questions',
        'difficulty_level': 'Difficulty Level',
        'easy_help': 'Simple questions',
        'medium_help': 'Moderate challenge',
        'hard_help': 'Tough questions, really wake you up!',
        'choose_wisely':
            'You need 3/5 correct answers to disable the alarm. Choose wisely!',
        'user': 'User',
        'quiz_type': 'Quiz Type',
        'biblical': 'Biblical',
        'secular': 'Secular',
        'difficulty': 'Difficulty',
        'tasks_reminders': 'Tasks & Reminders',
        'tap_add_task': 'Tap + to add a task or reminder',
        'quiz_preparing': 'Preparing quiz...',
        'answer_to_stop_alarm': 'Answer to Stop Alarm',
        'question_of': 'Question {current} of {total}',
        'see_results': 'See Results',
        'next_question': 'Next Question',
        'you_passed': 'You Passed!',
        'correct_count': '{correct}/5 correct',
        'great_work': 'Great work, {name}!',
        'need_3_correct': 'You need at least 3/5 correct to stop the alarm.',
        'biblical_result_quote':
            'Today is a gift from God. Every new morning is another opportunity to glorify Him through faithful work, wise decisions, and loving service. Do not waste the hours He has entrusted to you. Walk in obedience, seek His wisdom through prayer and Scripture, and remember that even the smallest acts of faithfulness matter in His kingdom.',
        'secular_result_quote':
            'A new day means a new chance to grow, learn, and move closer to your goals. The choices you make today will shape the person you become tomorrow. You do not need to be perfect today, just make progress. Get up with purpose and give your best.',
      };
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();
  @override
  bool isSupported(Locale locale) => ['en', 'ne'].contains(locale.languageCode);
  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);
  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
