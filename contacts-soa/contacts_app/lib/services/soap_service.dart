import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'api_exception.dart';

/// Client du service SOAP ValidationContact : requete HTTP POST contenant l'enveloppe SOAP.
class SoapService {
  static const String _namespace = 'http://contacts.example.tn/';

  static String _escape(String s) =>
      s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');

  static String _envelope(String operation, String param, String value) {
    return '<?xml version="1.0" encoding="UTF-8"?>'
        '<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:ns="$_namespace">'
        '<soapenv:Header/>'
        '<soapenv:Body>'
        '<ns:$operation><$param>${_escape(value)}</$param></ns:$operation>'
        '</soapenv:Body>'
        '</soapenv:Envelope>';
  }

  static Future<bool> _call(String operation, String param, String value) async {
    final r = await safeCall(
      () => http.post(
        Uri.parse(AppConfig.soapUrl),
        headers: {
          'Content-Type': 'text/xml; charset=utf-8',
          'SOAPAction': '""',
        },
        body: _envelope(operation, param, value),
      ),
      service: 'le service SOAP',
    );
    final body = utf8.decode(r.bodyBytes);
    if (r.statusCode != 200) {
      throw ApiException('Erreur du service SOAP (${r.statusCode})', r.statusCode);
    }
    final match = RegExp(r'<return>\s*(true|false)\s*</return>').firstMatch(body);
    if (match == null) {
      throw ApiException('Réponse SOAP inattendue');
    }
    return match.group(1) == 'true';
  }

  /// Operation SOAP validerNumero(numero)
  static Future<bool> validerNumero(String numero) => _call('validerNumero', 'numero', numero);

  /// Operation SOAP validerEmail(email)
  static Future<bool> validerEmail(String email) => _call('validerEmail', 'email', email);
}
