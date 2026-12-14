import 'package:flutter/foundation.dart';

import '../data/auth_api_client.dart';
import '../data/auth_store.dart';

enum AuthStatus { initializing, signedOut, authenticated }

class AuthController extends ChangeNotifier {
  AuthController({required AuthApiClient api, required AuthStore store})
    : _api = api,
      _store = store;

  final AuthApiClient _api;
  final AuthStore _store;

  AuthApiClient get api => _api;

  AuthStatus _status = AuthStatus.initializing;
  AuthStatus get status => _status;

  Future<void> restoreSession() async {
    final tokens = await _store.read();
    if (tokens == null || !tokens.hasUsableRefreshToken) {
      await _store.clear();
      _setStatus(AuthStatus.signedOut);
      return;
    }

    if (tokens.hasUsableAccessToken) {
      _setStatus(AuthStatus.authenticated);
      return;
    }

    try {
      await _api.refresh();
      _setStatus(AuthStatus.authenticated);
    } catch (_) {
      await _store.clear();
      _setStatus(AuthStatus.signedOut);
    }
  }

  Future<void> register({
    required String email,
    required String password,
  }) async {
    await _api.register(email: email, password: password);
    _setStatus(AuthStatus.authenticated);
  }

  Future<void> login({required String email, required String password}) async {
    await _api.login(email: email, password: password);
    _setStatus(AuthStatus.authenticated);
  }

  Future<void> logout() async {
    await _api.logout();
    _setStatus(AuthStatus.signedOut);
  }

  void _setStatus(AuthStatus value) {
    if (_status == value) return;
    _status = value;
    notifyListeners();
  }
}
