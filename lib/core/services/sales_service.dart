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
      throw _handleError(error, 'Unable to load sales. Please try again.');
    }
  }

  Future<Map<String, dynamic>> getOrderDetails({
    required int storeId,
    required int orderId,
  }) async {
    try {
      final response = await _apiService.dio.get(
        '/mobile/business/sales/$orderId',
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
        throw Exception('Invalid order details response.');
      }

      return Map<String, dynamic>.from(responseData['data']);
    } on DioException catch (error) {
      throw _handleError(
        error,
        'Unable to load order details. Please try again.',
      );
    }
  }

  Future<List<int>> downloadInvoice({
    required int storeId,
    required int orderId,
  }) async {
    try {
      final response = await _apiService.dio.get<List<int>>(
        '/mobile/business/sales/$orderId/invoice/download',
        options: Options(
          headers: {
            'X-Store-Id': storeId.toString(),
          },
          responseType: ResponseType.bytes,
        ),
      );

      final bytes = response.data;

      if (bytes == null || bytes.isEmpty) {
        throw Exception('The invoice PDF is empty.');
      }

      return bytes;
    } on DioException catch (error) {
      throw _handleError(
        error,
        'Unable to download invoice. Please try again.',
      );
    }
  }

  Exception _handleError(DioException error, String fallbackMessage) {
    final responseData = error.response?.data;

    if (responseData is Map) {
      final message = responseData['message'];

      if (message is String && message.isNotEmpty) {
        return Exception(message);
      }
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return Exception('Connection timed out. Please try again.');
    }

    if (error.type == DioExceptionType.connectionError) {
      return Exception(
        'Unable to connect to the server. Check your network connection.',
      );
    }

    return Exception(fallbackMessage);
  }
}