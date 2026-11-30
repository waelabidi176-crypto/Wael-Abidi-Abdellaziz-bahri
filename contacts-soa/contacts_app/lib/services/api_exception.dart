import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

/// Leve quand le serveur repond 401 : il faut revenir a la page de connexion.
class UnauthorizedException extends ApiException {
  UnauthorizedException() : super('Session expirée, veuillez vous reconnecter', 401);
}

/// Execute un appel HTTP et transforme toute erreur reseau en ApiException lisible.
Future<http.Response> safeCall(
  Future<http.Response> Function() call, {
  String service = 'le serveur',
}) async {
  try {
    return await call().timeout(const Duration(seconds: 15));
  } catch (_) {
    throw ApiException(
        'Impossible de joindre $service. Vérifiez qu\'il est démarré et que l\'adresse dans config.dart est correcte.');
  }
}

/// Extrait le champ "message" d'une reponse d'erreur JSON de l'API.
String errorMessage(http.Response r) {
  try {
    final body = jsonDecode(utf8.decode(r.bodyBytes));
    if (body is Map && body['message'] is String) {
      return body['message'] as String;
    }
  } catch (_) {}
  return 'Erreur ${r.statusCode}';
}
