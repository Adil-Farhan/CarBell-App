import 'package:dio/dio.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_exception.dart';
import 'auth_store.dart';
import 'auth_tokens.dart';

class AuthApiClient {
  AuthApiClient(this._store, {Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: AppConfig.apiBaseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 15),
              sendTimeout: const Duration(seconds: 15),
              headers: const {'Accept': 'application/json'},
            ),
          ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _attachAccessToken,
        onError: _refreshAndRetry,
      ),
    );
  }

  final AuthStore _store;
  final Dio _dio;
  Future<AuthTokens>? _refreshInFlight;

  Future<AuthTokens> register({
    required String email,
    required String password,
  }) async {
    return _authenticate('/api/v1/auth/register', email, password);
  }

  Future<AuthTokens> login({
    required String email,
    required String password,
  }) async {
    return _authenticate('/api/v1/auth/login', email, password);
  }

  Future<AuthTokens> refresh() async {
    final current = await _store.read();
    if (current == null || !current.hasUsableRefreshToken) {
      throw const ApiException(
        code: 'session_expired',
        message: 'Your session has expired. Please sign in again.',
      );
    }
    return _refresh(current.refreshToken);
  }

  Future<void> logout() async {
    final tokens = await _store.read();
    if (tokens == null) return;

    try {
      await _dio.post<void>(
        '/api/v1/auth/logout',
        data: {'refreshToken': tokens.refreshToken},
      );
    } on DioException {
      // Local sign-out must still complete if the server is unavailable.
    } finally {
      await _store.clear();
    }
  }

  Future<Map<String, dynamic>> getJson(String path) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(path);
      return response.data ?? const <String, dynamic>{};
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(path, data: data);
      return response.data ?? const <String, dynamic>{};
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<Map<String, dynamic>> putJson(String path, {Object? data}) async {
    try {
      final response = await _dio.put<Map<String, dynamic>>(path, data: data);
      return response.data ?? const <String, dynamic>{};
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> delete(String path) async {
    try {
      await _dio.delete<void>(path);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<AuthTokens> _authenticate(
    String path,
    String email,
    String password,
  ) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        path,
        data: {'email': email.trim(), 'password': password},
      );
      final tokens = AuthTokens.fromJson(response.data!);
      await _store.write(tokens);
      return tokens;
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> _attachAccessToken(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final tokens = await _store.read();
    if (tokens != null) {
      options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
    }
    handler.next(options);
  }

  Future<void> _refreshAndRetry(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final request = error.requestOptions;
    final isAuthRequest =
        request.path.startsWith('/api/v1/auth/register') ||
        request.path.startsWith('/api/v1/auth/login') ||
        request.path.startsWith('/api/v1/auth/refresh');
    final alreadyRetried = request.extra['authRetried'] == true;
    if (error.response?.statusCode != 401 || isAuthRequest || alreadyRetried) {
      handler.next(error);
      return;
    }

    try {
      final tokens = await _refreshOnce();
      request.extra['authRetried'] = true;
      request.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
      handler.resolve(await _dio.fetch<dynamic>(request));
    } catch (_) {
      await _store.clear();
      handler.next(error);
    }
  }

  Future<AuthTokens> _refreshOnce() {
    final existing = _refreshInFlight;
    if (existing != null) return existing;

    final future = refresh();
    _refreshInFlight = future;
    return future.whenComplete(() => _refreshInFlight = null);
  }

  Future<AuthTokens> _refresh(String refreshToken) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final tokens = AuthTokens.fromJson(response.data!);
      await _store.write(tokens);
      return tokens;
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
