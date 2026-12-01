import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../storage/token_storage.dart';

class ApiClient {
  final Dio dio;
  final TokenStorage tokenStorage;
  void Function(String reason)? onSessionInvalidated;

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
          final savedBaseUrl = await tokenStorage.getBaseUrl();
          if (savedBaseUrl != null && savedBaseUrl.isNotEmpty) {
            options.baseUrl = savedBaseUrl;
          }

          final token = await tokenStorage.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final status = error.response?.statusCode;
          final data = error.response?.data;
          final errorCode =
              data is Map<String, dynamic> ? data['error_code']?.toString() : null;

          final isLoginEndpoint = error.requestOptions.path.contains('/auth/login');

          if (!isLoginEndpoint &&
              (status == 401 ||
                  (status == 403 && errorCode == 'ACCOUNT_INACTIVE'))) {
            await tokenStorage.deleteToken();
            final message = data is Map<String, dynamic>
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
    final normalized = newBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    await tokenStorage.saveBaseUrl(normalized);
    dio.options.baseUrl = normalized;
  }

  Future<String> getCurrentBaseUrl() async {
    final saved = await tokenStorage.getBaseUrl();
    if (saved != null && saved.isNotEmpty) return saved;
    return ApiConfig.defaultBaseUrl;
  }
}

