import 'package:shared_preferences/shared_preferences.dart';

abstract final class OnboardingIntroPreferences {
  static const completionKey = 'dalm_onboarding_intro_completed';

  static Future<bool> isComplete() async =>
      (await SharedPreferences.getInstance()).getBool(completionKey) ?? false;

  static Future<void> markComplete() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(completionKey, true);
  }
}
