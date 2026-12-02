import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../models/user_model.dart';

class AuthRepository {
  final ApiClient _client;

  AuthRepository(this._client);

  Map<String, dynamic> _extractDataMap(dynamic responseBody) {
    if (responseBody is Map && responseBody['data'] is Map) {
      return Map<String, dynamic>.from(responseBody['data'] as Map);
    }
    throw const ApiException(
      message: 'Format respons server tidak valid. Pastikan URL API sudah benar.',
      errorCode: 'INVALID_RESPONSE',
    );
  }

  Future<({String token, UserModel user})> login({
    required String email,
    required String password,
    String deviceName = 'Flutter-Mobile',
  }) async {
    try {
      final response = await _client.dio.post(
        '/auth/login',
        data: {
          'email': email.trim(),
          'password': password,
          'device_name': deviceName,
        },
      );

      final data = _extractDataMap(response.data);
      final token = data['token']?.toString();
      final userRaw = data['user'];
      if (token == null || token.isEmpty || userRaw is! Map) {
        throw const ApiException(
          message: 'Data autentikasi dari server tidak lengkap.',
          errorCode: 'INVALID_RESPONSE',
        );
      }
      final user = UserModel.fromJson(Map<String, dynamic>.from(userRaw));

      await _client.tokenStorage.saveToken(token);
      return (token: token, user: user);
    } on ApiException {
      rethrow;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (_) {
      throw const ApiException(
        message: 'Gagal memproses respons login dari server.',
        errorCode: 'PARSE_ERROR',
      );
    }
  }

  Future<UserModel> me() async {
    try {
      final response = await _client.dio.get('/auth/me');
      final data = _extractDataMap(response.data);
      return UserModel.fromJson(data);
    } on ApiException {
      rethrow;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (_) {
      throw const ApiException(
        message: 'Gagal membaca data profil pengguna dari server.',
        errorCode: 'PARSE_ERROR',
      );
    }
  }

  Future<void> logout() async {
    try {
      await _client.dio.post('/auth/logout');
    } catch (_) {
      // Tetap lanjut hapus token lokal meskipun jaringan terputus
    } finally {
      await _client.tokenStorage.deleteToken();
    }
  }

  Future<UserModel> updateProfile({
    required String name,
    required String email,
    String? phoneNumber,
  }) async {
    try {
      final response = await _client.dio.put(
        '/auth/profile',
        data: {
          'name': name.trim(),
          'email': email.trim(),
          'phone_number': phoneNumber?.trim(),
        },
      );
      final data = _extractDataMap(response.data);
      return UserModel.fromJson(data);
    } on ApiException {
      rethrow;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (_) {
      throw const ApiException(
        message: 'Gagal memproses pembaruan profil dari server.',
        errorCode: 'PARSE_ERROR',
      );
    }
  }
}
