import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');
  static const String _key = 'app_language';
  Locale get locale => _locale;
  bool get isNepali => _locale.languageCode == 'ne';

  LanguageProvider() { _loadLanguage(); }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _locale = Locale(prefs.getString(_key) ?? 'en');
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    _locale = Locale(code);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, code);
    notifyListeners();
  }
}