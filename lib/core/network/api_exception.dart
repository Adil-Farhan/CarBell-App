import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({
    required this.code,
    required this.message,
    this.correlationId,
    this.statusCode,
    this.details,
  });

  factory ApiException.fromDio(DioException error) {
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      return ApiException(
        code: data['code']?.toString() ?? 'request_failed',
        message: data['message']?.toString() ?? _fallbackMessage(error),
        correlationId: data['correlationId']?.toString(),
        statusCode: error.response?.statusCode,
        details: data['details'] is Map<String, dynamic>
            ? data['details'] as Map<String, dynamic>
            : null,
      );
    }

    return ApiException(
      code: 'request_failed',
      message: _fallbackMessage(error),
      statusCode: error.response?.statusCode,
    );
  }

  final String code;
  final String message;
  final String? correlationId;
  final int? statusCode;
  final Map<String, dynamic>? details;

  static String _fallbackMessage(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout =>
        'CarBell could not reach the server. Check your connection and try again.',
      _ => 'Something went wrong. Please try again.',
    };
  }

  @override
  String toString() => 'ApiException($code): $message';
}
