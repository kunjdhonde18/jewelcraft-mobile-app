import 'package:dio/dio.dart';

import '../../config/api_config.dart';
import '../storage/token_storage.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();
  final TokenStorage _tokenStorage = TokenStorage();

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiService.dio.post(
        ApiConfig.loginEndpoint,
        data: {
          'email': email.trim(),
          'password': password,
        },
      );

      final responseData = response.data;

      if (responseData is! Map<String, dynamic> ||
          responseData['success'] != true ||
          responseData['data'] is! Map<String, dynamic>) {
        throw Exception('Unexpected response from the server.');
      }

      final data = responseData['data'] as Map<String, dynamic>;
      final token = data['token'];

      if (token is! String || token.isEmpty) {
        throw Exception('Authentication token was not received.');
      }

      await _tokenStorage.saveToken(token);

      return data;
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

      throw Exception('Login failed. Please try again.');
    }
  }

  Future<void> logout() async {
    try {
      await _apiService.dio.post(ApiConfig.logoutEndpoint);
    } finally {
      await _tokenStorage.deleteToken();
    }
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
  try {
    final response = await _apiService.dio.get(
      ApiConfig.profileEndpoint,
    );

    final responseData = response.data;

    if (responseData is! Map<String, dynamic> ||
        responseData['success'] != true ||
        responseData['data'] is! Map<String, dynamic>) {
      throw Exception('Invalid session response.');
    }

    return responseData['data'] as Map<String, dynamic>;
  } on DioException catch (error) {
    if (error.response?.statusCode == 401 ||
        error.response?.statusCode == 403) {
      await _tokenStorage.deleteToken();
    }

    rethrow;
  }
}
}