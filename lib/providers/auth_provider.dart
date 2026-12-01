import 'package:flutter/foundation.dart';

import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';

enum AuthStatus { initializing, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;
  final ApiClient _apiClient;

  AuthStatus _status = AuthStatus.initializing;
  UserModel? _user;
  String? _sessionNotice;

  AuthProvider({
    required AuthRepository authRepository,
    required ApiClient apiClient,
  })  : _authRepository = authRepository,
        _apiClient = apiClient {
    _apiClient.onSessionInvalidated = (reason) {
      _user = null;
      _status = AuthStatus.unauthenticated;
      _sessionNotice = reason;
      notifyListeners();
    };
  }

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get sessionNotice => _sessionNotice;

  void clearSessionNotice() {
    _sessionNotice = null;
  }

  Future<void> initialize() async {
    _status = AuthStatus.initializing;
    notifyListeners();

    final token = await _apiClient.tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    try {
      _user = await _authRepository.me();
      _status = AuthStatus.authenticated;
    } on ApiException {
      await _apiClient.tokenStorage.deleteToken();
      _user = null;
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<void> login({required String email, required String password}) async {
    _sessionNotice = null;
    final result = await _authRepository.login(email: email, password: password);
    _user = result.user;
    _status = AuthStatus.authenticated;
    notifyListeners();
  }

  Future<void> refreshUser() async {
    _user = await _authRepository.me();
    notifyListeners();
  }

  Future<void> logout() async {
    await _authRepository.logout();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}

