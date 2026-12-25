import 'package:shared_preferences/shared_preferences.dart';

/// Persists whether the first-launch onboarding has been completed.
class OnboardingRepository {
  OnboardingRepository(this._prefs);

  static const storageKey = 'onboarding_completed';

  final SharedPreferences _prefs;

  bool get isCompleted => _prefs.getBool(storageKey) ?? false;

  Future<void> complete() async {
    await _prefs.setBool(storageKey, true);
  }
}
