import 'package:url_launcher/url_launcher.dart';

/// Ouvre les applications Telephone / Messages / Email. Retourne false en cas d'echec.
class LauncherService {
  static Future<bool> _open(String scheme, String path) async {
    final uri = Uri(scheme: scheme, path: path);
    try {
      return await launchUrl(uri);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> call(String phone) => _open('tel', phone);
  static Future<bool> sms(String phone) => _open('sms', phone);
  static Future<bool> email(String email) => _open('mailto', email);
}
