class AppConfig {
  static const String _devUrl  = 'http://localhost:5000/api';
  static const String _prodUrl = 'https://api.fashionhub.com/api';
  static const bool isProduction = false;

  static String get baseUrl    => isProduction ? _prodUrl : _devUrl;
  static String get serverRoot => baseUrl.replaceAll('/api', '');

  static const String appName = 'FashionHub Admin';
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration uploadTimeout  = Duration(seconds: 60);
}
