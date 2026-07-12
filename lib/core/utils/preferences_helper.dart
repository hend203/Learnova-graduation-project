import 'package:shared_preferences/shared_preferences.dart';

class PreferencesHelper {
  static const String _keySelectedTopics = 'selected_topics';
  static const String _keyWelcomeShown = 'welcome_shown';
  static const String _keyOnboardingCompleted = 'onboarding_completed';

  static const String _keyLanguage = 'language';
  static const String _keyToken = 'token';
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
  }

  static Future<void> saveLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_keyLanguage, language);
  }

  static Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(_keyLanguage) ?? 'en';
  }

  static Future<void> saveSelectedTopics(Set<String> topics) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keySelectedTopics, topics.toList());
  }

  static Future<Set<String>> getSelectedTopics() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_keySelectedTopics) ?? [];
    return list.toSet();
  }

  static Future<void> clearSelectedTopics() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keySelectedTopics);
  }

  static Future<void> setWelcomeShown(bool shown) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyWelcomeShown, shown);
  }

  static Future<bool> isWelcomeShown() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyWelcomeShown) ?? false;
  }

  static Future<void> setOnboardingCompleted(bool completed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboardingCompleted, completed);
  }

  static Future<bool> isOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyOnboardingCompleted) ?? false;
  }
}
