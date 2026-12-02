import 'package:flutter/foundation.dart';

import '../core/network/api_client.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';

enum AuthStatus { initializing, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;
  final ApiClient _apiClient;

  AuthStatus _status = AuthStatus.initializing;
  UserModel? _user;
  String? _sessionNotice;
  bool _isDisposed = false;

  AuthProvider({required this._authRepository, required this._apiClient}) {
    _apiClient.onSessionInvalidated = (reason) {
      _user = null;
      _status = AuthStatus.unauthenticated;
      _sessionNotice = reason;
      _safeNotify();
    };
  }

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get sessionNotice => _sessionNotice;

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _apiClient.onSessionInvalidated = null;
    super.dispose();
  }

  void clearSessionNotice() {
    _sessionNotice = null;
  }

  Future<void> initialize() async {
    _status = AuthStatus.initializing;

    try {
      final token = await _apiClient.tokenStorage.getToken();
      if (token == null || token.isEmpty) {
        _status = AuthStatus.unauthenticated;
        _safeNotify();
        return;
      }

      _user = await _authRepository.me();
      _status = AuthStatus.authenticated;
    } catch (e) {
      debugPrint('AuthProvider.initialize gagal: $e');
      try {
        await _apiClient.tokenStorage.deleteToken();
      } catch (_) {}
      _user = null;
      _status = AuthStatus.unauthenticated;
    }
    _safeNotify();
  }

  Future<void> login({required String email, required String password}) async {
    _sessionNotice = null;
    final result = await _authRepository.login(
      email: email,
      password: password,
    );
    _user = result.user;
    _status = AuthStatus.authenticated;
    _safeNotify();
  }

  Future<void> refreshUser() async {
    _user = await _authRepository.me();
    _safeNotify();
  }

  Future<void> logout() async {
    try {
      await _authRepository.logout();
    } finally {
      _user = null;
      _status = AuthStatus.unauthenticated;
      _safeNotify();
    }
  }
}
