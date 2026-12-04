import 'package:flutter/foundation.dart';

class ApiConfig {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5000/api';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://192.168.1.10:5000/api';

      case TargetPlatform.windows:
        return 'http://localhost:5000/api';

      default:
        return 'http://localhost:5000/api';
    }
  }

  static const String authEndpoint = '/auth';
  static const String categoryEndpoint = '/categories';
  static const String productEndpoint = '/products';
  static const String cartEndpoint = '/cart';
  static const String adminEndpoint = '/admin';
}