import 'package:dio/dio.dart';

import '../../config/api_config.dart';
import 'api_service.dart';

class DashboardService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> getDashboard({
    required int storeId,
  }) async {
    try {
      final response = await _apiService.dio.get(
        ApiConfig.dashboardEndpoint,
        options: Options(
          headers: {
            'X-Store-Id': storeId.toString(),
          },
        ),
      );

      final responseData = response.data;

      if (responseData is! Map) {
        throw Exception('Invalid dashboard response.');
      }

      final data = responseData['data'] ?? responseData;

      if (data is! Map) {
        throw Exception('Dashboard data is unavailable.');
      }

      return Map<String, dynamic>.from(data);
    } on DioException catch (error) {
      final responseData = error.response?.data;

      if (responseData is Map) {
        final message = responseData['message'];

        if (message is String && message.isNotEmpty) {
          throw Exception(message);
        }
      }

      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        throw Exception('Connection timed out. Please try again.');
      }

      if (error.type == DioExceptionType.connectionError) {
        throw Exception(
          'Unable to connect to the server. Check your network connection.',
        );
      }

      throw Exception('Unable to load dashboard. Please try again.');
    }
  }
}