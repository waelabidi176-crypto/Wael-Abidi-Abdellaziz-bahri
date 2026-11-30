import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import 'api_exception.dart';

class AuthService {
  static const String _tokenKey = 'auth_token';
  static const String _emailKey = 'auth_email';
  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json; charset=utf-8',
  };

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_emailKey);
  }

  /// Lit la date d'expiration ("exp") du jeton JWT.
  static bool _isExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;
      final payload = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
      final exp = (jsonDecode(payload) as Map<String, dynamic>)['exp'] as int;
      final nowSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      return nowSeconds >= exp;
    } catch (_) {
      return true;
    }
  }

  /// Vrai si un jeton valide (non expire) est enregistre : session active.
  static Future<bool> isSessionActive() async {
    final token = await getToken();
    if (token == null || _isExpired(token)) {
      await logout();
      return false;
    }
    return true;
  }

  static Future<void> register(String email, String password, String confirm) async {
    final r = await safeCall(
      () => http.post(
        Uri.parse('${AppConfig.restBase}/auth/register'),
        headers: _jsonHeaders,
        body: jsonEncode({
          'email': email,
          'password': password,
          'confirmPassword': confirm,
        }),
      ),
      service: 'l\'API REST',
    );
    if (r.statusCode != 201) {
      throw ApiException(errorMessage(r), r.statusCode);
    }
  }

  static Future<void> login(String email, String password) async {
    final r = await safeCall(
      () => http.post(
        Uri.parse('${AppConfig.restBase}/auth/login'),
        headers: _jsonHeaders,
        body: jsonEncode({'email': email, 'password': password}),
      ),
      service: 'l\'API REST',
    );
    if (r.statusCode != 200) {
      throw ApiException(errorMessage(r), r.statusCode);
    }
    final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, data['token'] as String);
    await prefs.setString(_emailKey, data['email'] as String);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_emailKey);
  }
}
