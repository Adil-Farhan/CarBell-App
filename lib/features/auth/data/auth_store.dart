import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/config/app_config.dart';
import 'auth_tokens.dart';

abstract interface class AuthStore {
  Future<AuthTokens?> read();
  Future<void> write(AuthTokens tokens);
  Future<void> clear();
}

class SecureAuthStore implements AuthStore {
  SecureAuthStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  // Never replay local development credentials against a deployed API.
  static const _prefix = AppConfig.apiBaseUrl == 'http://127.0.0.1:5192'
      ? 'auth'
      : 'auth.${AppConfig.apiBaseUrl}';
  static const _accessTokenKey = '$_prefix.access_token';
  static const _accessExpiryKey = '$_prefix.access_expires_at';
  static const _refreshTokenKey = '$_prefix.refresh_token';
  static const _refreshExpiryKey = '$_prefix.refresh_expires_at';

  final FlutterSecureStorage _storage;

  @override
  Future<AuthTokens?> read() async {
    final values = await _storage.readAll();
    final accessToken = values[_accessTokenKey];
    final accessExpiry = values[_accessExpiryKey];
    final refreshToken = values[_refreshTokenKey];
    final refreshExpiry = values[_refreshExpiryKey];
    if (accessToken == null ||
        accessExpiry == null ||
        refreshToken == null ||
        refreshExpiry == null) {
      return null;
    }

    try {
      return AuthTokens(
        accessToken: accessToken,
        accessTokenExpiresAt: DateTime.parse(accessExpiry),
        refreshToken: refreshToken,
        refreshTokenExpiresAt: DateTime.parse(refreshExpiry),
      );
    } on FormatException {
      await clear();
      return null;
    }
  }

  @override
  Future<void> write(AuthTokens tokens) async {
    await _storage.write(key: _accessTokenKey, value: tokens.accessToken);
    await _storage.write(
      key: _accessExpiryKey,
      value: tokens.accessTokenExpiresAt.toUtc().toIso8601String(),
    );
    await _storage.write(key: _refreshTokenKey, value: tokens.refreshToken);
    await _storage.write(
      key: _refreshExpiryKey,
      value: tokens.refreshTokenExpiresAt.toUtc().toIso8601String(),
    );
  }

  @override
  Future<void> clear() async {
    await Future.wait([
      _storage.delete(key: _accessTokenKey),
      _storage.delete(key: _accessExpiryKey),
      _storage.delete(key: _refreshTokenKey),
      _storage.delete(key: _refreshExpiryKey),
    ]);
  }
}
