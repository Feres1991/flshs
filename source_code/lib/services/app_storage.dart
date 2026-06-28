import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppStorage {
  // Secure storage (for sensitive data like tokens)
  static final _secureStorage = FlutterSecureStorage();

  // Lazy singleton for SharedPreferences
  static SharedPreferences? _prefs;

  static Future<SharedPreferences> get sharedPrefs async => _prefs ??= await SharedPreferences.getInstance();

  // 🔐 Secure Keys
  static const _accessTokenKey = 'accessToken';

  // 💾 Shared Prefs Keys
  static const _onboardingKey = 'onboarding_complete';
  static const _themeModeKey = 'theme_mode';
  static const _appSettingsKey = 'app_settings';
  static const _userKey = 'user';

  // 🔐 Access Token
  static Future<void> saveAccessToken(String token) async => await _secureStorage.write(key: _accessTokenKey, value: token);

  static Future<String?> getAccessToken() async => await _secureStorage.read(key: _accessTokenKey);

  static Future<void> clearSecureData() async => await _secureStorage.deleteAll();

  // 🧭 Onboarding
  static Future<void> setOnboard(bool complete) async {
    final prefs = await sharedPrefs;
    await prefs.setBool(_onboardingKey, complete);
  }

  static Future<bool> isOnboard() async {
    final prefs = await sharedPrefs;
    return prefs.getBool(_onboardingKey) ?? false;
  }

  // 🎨 Theme Mode
  static Future<void> saveThemeMode(String mode) async {
    final prefs = await sharedPrefs;
    await prefs.setString(_themeModeKey, mode); // 'light', 'dark', 'system'
  }

  static Future<String?> getThemeMode() async {
    final prefs = await sharedPrefs;
    return prefs.getString(_themeModeKey);
  }

  // ⚙️ App Settings
  static Future<void> saveAppSettings(String settingsJson) async {
    final prefs = await sharedPrefs;
    await prefs.setString(_appSettingsKey, settingsJson);
  }

  static Future<String?> getAppSettings() async {
    final prefs = await sharedPrefs;
    return prefs.getString(_appSettingsKey);
  }

  // 👤 User Data
  static Future<void> saveUser(String userJson) async {
    final prefs = await sharedPrefs;
    await prefs.setString(_userKey, userJson);
  }

  static Future<String?> getUser() async {
    final prefs = await sharedPrefs;
    return prefs.getString(_userKey);
  }

  // 🧹 Clear everything
  static Future<void> clearAllPrefs() async {
    final prefs = await sharedPrefs;
    await prefs.clear();
  }
}
