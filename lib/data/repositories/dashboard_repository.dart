import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../models/dashboard_model.dart';

class DashboardRepository {
  final ApiClient _client;

  DashboardRepository(this._client);

  Map<String, dynamic> _extractDataMap(dynamic responseBody) {
    if (responseBody is Map && responseBody['data'] is Map) {
      return Map<String, dynamic>.from(responseBody['data'] as Map);
    }
    throw const ApiException(
      message: 'Format respons dashboard dari server tidak valid.',
      errorCode: 'INVALID_RESPONSE',
    );
  }

  Future<DashboardSummaryModel> fetchSummary({String period = 'today'}) async {
    try {
      final response = await _client.dio.get(
        '/dashboard',
        queryParameters: {'period': period},
      );
      final data = _extractDataMap(response.data);
      return DashboardSummaryModel.fromJson(data);
    } on ApiException {
      rethrow;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (_) {
      throw const ApiException(
        message: 'Gagal memuat data dashboard dari server.',
        errorCode: 'PARSE_ERROR',
      );
    }
  }

  Future<String> fetchBusinessInsight({bool refresh = false}) async {
    try {
      final response = await _client.dio.get(
        '/ai/business-insight',
        queryParameters: {'refresh': refresh},
      );
      final data = _extractDataMap(response.data);
      return data['insight']?.toString() ?? '';
    } on ApiException {
      rethrow;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (_) {
      throw const ApiException(
        message: 'Gagal memuat analisis AI dari server.',
        errorCode: 'PARSE_ERROR',
      );
    }
  }
}
