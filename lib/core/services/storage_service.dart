import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class StorageService {
  StorageService._();
  static StorageService? _instance;
  static SharedPreferences? _prefs;

  static Future<StorageService> getInstance() async {
    _instance ??= StorageService._();
    _prefs ??= await SharedPreferences.getInstance();
    return _instance!;
  }

  // ─── Auth ─────────────────────────────────────────────────
  Future<void> saveAuthToken(String token) =>
      _prefs!.setString(AppConstants.keyAuthToken, token);

  String? getAuthToken() => _prefs!.getString(AppConstants.keyAuthToken);

  Future<void> saveUserId(String userId) =>
      _prefs!.setString(AppConstants.keyUserId, userId);

  String? getUserId() => _prefs!.getString(AppConstants.keyUserId);

  Future<void> clearAuth() async {
    await _prefs!.remove(AppConstants.keyAuthToken);
    await _prefs!.remove(AppConstants.keyRefreshToken);
    await _prefs!.remove(AppConstants.keyUserId);
  }

  // ─── Onboarding ───────────────────────────────────────────
  Future<void> setOnboardingSeen() =>
      _prefs!.setBool(AppConstants.keyOnboardingSeen, true);

  bool hasSeenOnboarding() =>
      _prefs!.getBool(AppConstants.keyOnboardingSeen) ?? false;

  // ─── PIN ──────────────────────────────────────────────────
  Future<void> savePin(String pin) =>
      _prefs!.setString(AppConstants.keyPin, pin);

  String? getPin() => _prefs!.getString(AppConstants.keyPin);

  bool hasPin() => _prefs!.containsKey(AppConstants.keyPin);

  // ─── Biometrics ───────────────────────────────────────────
  Future<void> setBiometricEnabled(bool enabled) =>
      _prefs!.setBool(AppConstants.keyBiometricEnabled, enabled);

  bool isBiometricEnabled() =>
      _prefs!.getBool(AppConstants.keyBiometricEnabled) ?? false;

  // ─── Language ─────────────────────────────────────────────
  Future<void> setLanguage(String lang) =>
      _prefs!.setString(AppConstants.keyLanguage, lang);

  String getLanguage() => _prefs!.getString(AppConstants.keyLanguage) ?? 'fr';

  // ─── Dark Mode ────────────────────────────────────────────
  Future<void> setDarkMode(bool enabled) =>
      _prefs!.setBool(AppConstants.keyDarkMode, enabled);

  bool isDarkMode() => _prefs!.getBool(AppConstants.keyDarkMode) ?? false;

  // ─── Notifications ────────────────────────────────────────
  Future<void> setNotificationsEnabled(bool enabled) =>
      _prefs!.setBool(AppConstants.keyNotificationsEnabled, enabled);

  bool areNotificationsEnabled() =>
      _prefs!.getBool(AppConstants.keyNotificationsEnabled) ?? true;

  // ─── Generic ──────────────────────────────────────────────
  Future<void> setString(String key, String value) =>
      _prefs!.setString(key, value);

  String? getString(String key) => _prefs!.getString(key);

  Future<void> setBool(String key, bool value) =>
      _prefs!.setBool(key, value);

  bool? getBool(String key) => _prefs!.getBool(key);

  Future<void> remove(String key) => _prefs!.remove(key);

  Future<void> clearAll() => _prefs!.clear();
}
