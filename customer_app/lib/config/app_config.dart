import 'package:flutter/foundation.dart' show kIsWeb;

class AppConfig {
  // Web (Chrome) → localhost | Android emulator → 10.0.2.2
  // iOS simulator → localhost | Physical device → your LAN IP
  // Production    → https://api.yourdomain.com/api
  static const String _prodUrl = 'https://api.fashionhub.com/api';
  static const bool isProduction = false;

  static String get _devUrl =>
      kIsWeb ? 'http://localhost:5000/api' : 'http://10.0.2.2:5000/api';

  static String get baseUrl    => isProduction ? _prodUrl : _devUrl;
  static String get serverRoot => baseUrl.replaceAll('/api', '');

  static const String appName = 'FashionHub';
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration uploadTimeout  = Duration(seconds: 60);
}
