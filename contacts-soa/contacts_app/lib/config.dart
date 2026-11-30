/// Adresses des serveurs.
/// - Emulateur Android : localhost = "localhost" du PC.
/// - Telephone reel (meme Wi-Fi que le PC) : mettre l'IP du PC, ex. '192.168.1.20'.
class AppConfig {
  static const String host = 'localhost';

  /// API REST (Spring Boot)
  static const String restBase = 'http://$host:8081';

  /// Service SOAP ValidationContact (GlassFish)
  static const String soapUrl = 'http://$host:8080/contacts-soap/ValidationContact';
}
