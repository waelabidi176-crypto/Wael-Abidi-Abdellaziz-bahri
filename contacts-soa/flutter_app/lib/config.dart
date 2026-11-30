class AppConfig {
  static const String host = 'localhost';

  /// API REST (Spring Boot)
  static const String restBase = 'http://$host:8081';

  /// Service SOAP ValidationContact (GlassFish)
  static const String soapUrl = 'http://$host:8080/contacts-soap/ValidationContact';
}