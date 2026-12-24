import 'package:shared_preferences/shared_preferences.dart';

/// Unprefixed keys matching Android SharedPreferences names.
class SessionStore {
  SessionStore({SharedPreferencesAsync? prefs})
      : _prefs = prefs ?? SharedPreferencesAsync();

  static const String apiUrlKey = 'apiurl';
  static const String accessTokenKey = 'accesstoken';
  static const String isLoggedInKey = 'isloggedin';

  final SharedPreferencesAsync _prefs;

  Future<String?> apiUrl() => _prefs.getString(apiUrlKey);

  Future<void> setApiUrl(String value) => _prefs.setString(apiUrlKey, value);

  Future<String?> accessToken() => _prefs.getString(accessTokenKey);

  Future<void> setAccessToken(String value) =>
      _prefs.setString(accessTokenKey, value);

  Future<bool> isLoggedIn() async =>
      await _prefs.getBool(isLoggedInKey) ?? false;

  Future<void> setLoggedIn(bool value) => _prefs.setBool(isLoggedInKey, value);
}
