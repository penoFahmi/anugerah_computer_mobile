import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../models/dashboard_model.dart';

class DashboardRepository {
  final ApiClient _client;

  DashboardRepository(this._client);

  Future<DashboardSummaryModel> fetchSummary({String period = 'today'}) async {
    try {
      final response = await _client.dio.get(
        '/dashboard',
        queryParameters: {'period': period},
      );
      final data = response.data['data'] as Map<String, dynamic>;
      return DashboardSummaryModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<String> fetchBusinessInsight({bool refresh = false}) async {
    try {
      final response = await _client.dio.get(
        '/ai/business-insight',
        queryParameters: {'refresh': refresh},
      );
      final data = response.data['data'] as Map<String, dynamic>;
      return data['insight']?.toString() ?? '';
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

