import 'package:shared_preferences/shared_preferences.dart';

final class AuthSession {
  AuthSession._();

  static String? _cachedToken; // in-memory cache

  static Future<String?> getToken() async {
    if (_cachedToken != null) return _cachedToken;

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      _cachedToken = prefs.getString('access_token');
      return _cachedToken;
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveToken(String token) async {
    _cachedToken = token; // update memory cache
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', token);
    } catch (_) {}
  }

  static Future<void> clear() async {
    _cachedToken = null; // clear memory cache
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove('access_token');
    } catch (_) {}
  }
}
