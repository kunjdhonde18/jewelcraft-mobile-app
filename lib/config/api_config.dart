class ApiConfig {
  static const String baseUrl = 'http://192.168.0.156:8000/api';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);

  static const String loginEndpoint = '/mobile/login';
  static const String profileEndpoint = '/mobile/me';
  static const String dashboardEndpoint = '/mobile/business/dashboard';
  static const String logoutEndpoint = '/mobile/logout';
}