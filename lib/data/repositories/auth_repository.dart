import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../models/user_model.dart';

class AuthRepository {
  final ApiClient _client;

  AuthRepository(this._client);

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

      final data = response.data['data'] as Map<String, dynamic>;
      final token = data['token'] as String;
      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);

      await _client.tokenStorage.saveToken(token);
      return (token: token, user: user);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<UserModel> me() async {
    try {
      final response = await _client.dio.get('/auth/me');
      final data = response.data['data'] as Map<String, dynamic>;
      return UserModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> logout() async {
    try {
      await _client.dio.post('/auth/logout');
    } on DioException {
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
      return UserModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

