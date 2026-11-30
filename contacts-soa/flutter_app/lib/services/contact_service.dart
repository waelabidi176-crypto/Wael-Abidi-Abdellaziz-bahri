import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/contact.dart';
import 'api_exception.dart';
import 'auth_service.dart';

/// Appels vers l'API REST /contacts (jeton JWT dans l'en-tete Authorization).
class ContactService {
  static Future<Map<String, String>> _headers() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json; charset=utf-8',
      'Authorization': 'Bearer ${token ?? ''}',
    };
  }

  static Future<http.Response> _check(http.Response r, List<int> okCodes) async {
    if (r.statusCode == 401) {
      await AuthService.logout();
      throw UnauthorizedException();
    }
    if (!okCodes.contains(r.statusCode)) {
      throw ApiException(errorMessage(r), r.statusCode);
    }
    return r;
  }

  static Future<List<Contact>> list({String nom = '', String tri = 'asc'}) async {
    final uri = Uri.parse('${AppConfig.restBase}/contacts')
        .replace(queryParameters: {'nom': nom, 'tri': tri});
    final headers = await _headers();
    final r = await _check(
      await safeCall(() => http.get(uri, headers: headers), service: 'l\'API REST'),
      [200],
    );
    final data = jsonDecode(utf8.decode(r.bodyBytes)) as List<dynamic>;
    return data.map((e) => Contact.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<Contact> get(int id) async {
    final headers = await _headers();
    final r = await _check(
      await safeCall(
        () => http.get(Uri.parse('${AppConfig.restBase}/contacts/$id'), headers: headers),
        service: 'l\'API REST',
      ),
      [200],
    );
    return Contact.fromJson(jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>);
  }

  static Future<Contact> create(Contact c) async {
    final headers = await _headers();
    final r = await _check(
      await safeCall(
        () => http.post(
          Uri.parse('${AppConfig.restBase}/contacts'),
          headers: headers,
          body: jsonEncode(c.toJson()),
        ),
        service: 'l\'API REST',
      ),
      [201],
    );
    return Contact.fromJson(jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>);
  }

  static Future<Contact> update(Contact c) async {
    final headers = await _headers();
    final r = await _check(
      await safeCall(
        () => http.put(
          Uri.parse('${AppConfig.restBase}/contacts/${c.id}'),
          headers: headers,
          body: jsonEncode(c.toJson()),
        ),
        service: 'l\'API REST',
      ),
      [200],
    );
    return Contact.fromJson(jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>);
  }

  static Future<void> delete(int id) async {
    final headers = await _headers();
    await _check(
      await safeCall(
        () => http.delete(Uri.parse('${AppConfig.restBase}/contacts/$id'), headers: headers),
        service: 'l\'API REST',
      ),
      [204],
    );
  }
}
