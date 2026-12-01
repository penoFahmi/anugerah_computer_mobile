import 'package:flutter/foundation.dart';

class ApiConfig {
  /// Default base URL menyesuaikan platform:
  /// - Android Emulator: 10.0.2.2 merujuk ke localhost host PC.
  /// - Web / Desktop / iOS Simulator: 127.0.0.1.
  /// User juga dapat mengubah URL ini langsung dari layar Login (untuk HP fisik via IP LAN / Cloudflare Tunnel).
  static String get defaultBaseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api/v1';
    }
    return 'http://127.0.0.1:8000/api/v1';
  }

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}

