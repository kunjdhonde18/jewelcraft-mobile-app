import 'package:dio/dio.dart';

import 'api_service.dart';

class SalesService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> getSales({
    required int storeId,
    String? search,
    String? status,
    String? paymentStatus,
    int page = 1,
  }) async {
    try {
      final response = await _apiService.dio.get(
        '/mobile/business/sales',
        queryParameters: {
          'page': page,
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
          if (status != null && status.isNotEmpty)
            'status': status,
          if (paymentStatus != null && paymentStatus.isNotEmpty)
            'payment_status': paymentStatus,
        },
        options: Options(
          headers: {
            'X-Store-Id': storeId.toString(),
          },
        ),
      );

      final responseData = response.data;

      if (responseData is! Map ||
          responseData['success'] != true ||
          responseData['data'] is! Map) {
        throw Exception('Invalid sales response.');
      }

      return Map<String, dynamic>.from(responseData['data']);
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

      throw Exception('Unable to load sales. Please try again.');
    }
  }
}