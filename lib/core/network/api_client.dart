import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../storage/token_storage.dart';
import 'api_exception.dart';

class ApiClient {
  final Dio dio;
  final TokenStorage tokenStorage;
  void Function(String reason)? onSessionInvalidated;

  static String? normalizeValidBaseUrl(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim().replaceAll(RegExp(r'/+$'), '');
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return null;
    }
    return trimmed;
  }

  ApiClient({required this.tokenStorage})
      : dio = Dio(
          BaseOptions(
            baseUrl: ApiConfig.defaultBaseUrl,
            connectTimeout: ApiConfig.connectTimeout,
            receiveTimeout: ApiConfig.receiveTimeout,
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            final savedBaseUrl = normalizeValidBaseUrl(
              await tokenStorage.getBaseUrl(),
            );
            if (savedBaseUrl != null) {
              options.baseUrl = savedBaseUrl;
            }

            final token = await tokenStorage.getToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          } catch (_) {
            // Jangan biarkan error storage memutus request / crash app
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final status = error.response?.statusCode;
          final data = error.response?.data;
          final errorCode = data is Map ? data['error_code']?.toString() : null;

          final isLoginEndpoint = error.requestOptions.path.contains('/auth/login');

          if (!isLoginEndpoint &&
              (status == 401 ||
                  (status == 403 && errorCode == 'ACCOUNT_INACTIVE'))) {
            try {
              await tokenStorage.deleteToken();
            } catch (_) {}
            final message = data is Map
                ? (data['message']?.toString() ?? 'Sesi berakhir. Silakan login ulang.')
                : 'Sesi berakhir. Silakan login ulang.';
            onSessionInvalidated?.call(message);
          }

          handler.next(error);
        },
      ),
    );
  }

  Future<void> setBaseUrl(String newBaseUrl) async {
    final normalized = normalizeValidBaseUrl(newBaseUrl);
    if (normalized == null) {
      throw const ApiException(
        message: 'Format URL tidak valid. Gunakan awalan http:// atau https://.',
        errorCode: 'INVALID_URL',
      );
    }
    await tokenStorage.saveBaseUrl(normalized);
    dio.options.baseUrl = normalized;
  }

  Future<String> getCurrentBaseUrl() async {
    final saved = normalizeValidBaseUrl(await tokenStorage.getBaseUrl());
    if (saved != null) return saved;
    return ApiConfig.defaultBaseUrl;
  }
}
