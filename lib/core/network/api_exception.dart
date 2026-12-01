import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? errorCode;
  final Map<String, List<String>> fieldErrors;

  const ApiException({
    required this.message,
    this.statusCode,
    this.errorCode,
    this.fieldErrors = const {},
  });

  String? firstFieldError(String field) {
    final errors = fieldErrors[field];
    if (errors == null || errors.isEmpty) return null;
    return errors.first;
  }

  factory ApiException.fromDioException(DioException e) {
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;

    if (data is Map<String, dynamic>) {
      final rawErrors = data['errors'];
      final parsedErrors = <String, List<String>>{};

      if (rawErrors is Map) {
        for (final entry in rawErrors.entries) {
          final key = entry.key.toString();
          if (entry.value is List) {
            parsedErrors[key] =
                (entry.value as List).map((item) => item.toString()).toList();
          } else {
            parsedErrors[key] = [entry.value.toString()];
          }
        }
      }

      return ApiException(
        message: data['message']?.toString() ?? 'Terjadi kesalahan pada server.',
        statusCode: statusCode,
        errorCode: data['error_code']?.toString(),
        fieldErrors: parsedErrors,
      );
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return const ApiException(
        message: 'Koneksi ke server melebihi batas waktu. Periksa jaringan Anda.',
        errorCode: 'TIMEOUT',
      );
    }

    if (e.type == DioExceptionType.connectionError) {
      return const ApiException(
        message: 'Tidak dapat terhubung ke server. Pastikan server Laravel aktif & URL benar.',
        errorCode: 'CONNECTION_ERROR',
      );
    }

    return ApiException(
      message: e.message ?? 'Terjadi kesalahan jaringan yang tidak diketahui.',
      statusCode: statusCode,
    );
  }

  @override
  String toString() => message;
}

