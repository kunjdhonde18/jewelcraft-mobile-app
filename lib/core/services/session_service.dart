import 'package:flutter/foundation.dart';

import '../storage/token_storage.dart';
import 'auth_service.dart';

class SessionService extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final TokenStorage _tokenStorage = TokenStorage();

  bool _isAuthenticated = false;
  bool _isCheckingSession = true;
  Map<String, dynamic>? _sessionData;

  bool get isAuthenticated => _isAuthenticated;
  bool get isCheckingSession => _isCheckingSession;
  Map<String, dynamic>? get sessionData => _sessionData;

  Future<void> checkSession() async {
    _isCheckingSession = true;
    notifyListeners();

    try {
      final hasToken = await _tokenStorage.hasToken();

      if (!hasToken) {
        _isAuthenticated = false;
        _sessionData = null;
        return;
      }

      _sessionData = await _authService.getCurrentUser();
      _isAuthenticated = true;
    } catch (_) {
      _isAuthenticated = false;
      _sessionData = null;
    } finally {
      _isCheckingSession = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final data = await _authService.login(
      email: email,
      password: password,
    );

    _sessionData = data;
    _isAuthenticated = true;
    notifyListeners();

    return data;
  }

  Future<void> logout() async {
    try {
      await _authService.logout();
    } finally {
      _sessionData = null;
      _isAuthenticated = false;
      notifyListeners();
    }
  }
}