import 'package:dio/dio.dart';

/// Classification of application errors used for consistent UI handling.
enum AppErrorType {
  unknown,
  noInternet,
  timeout,
  unauthorized,
  forbidden,
  validation,
  server,
  expiredToken,
  refreshTokenFailure,
  googleAuthFailure,
}

/// Centralized application exception. All errors surfaced to the user are
/// instances of this class; raw stack traces and internal server details are
/// never exposed directly.
class AppException implements Exception {
  final AppErrorType type;
  final String message;
  final String? code;
  final StackTrace? stackTrace;

  const AppException({
    required this.type,
    required this.message,
    this.code,
    this.stackTrace,
  });

  /// Converts a [DioException] into a user-friendly [AppException].
  factory AppException.fromDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionError:
        return AppException(
          type: AppErrorType.noInternet,
          message: 'No internet connection. Please check your network and try again.',
          code: error.response?.statusCode.toString(),
        );
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionTimeout:
        return AppException(
          type: AppErrorType.timeout,
          message: 'The request timed out. Please try again.',
          code: error.response?.statusCode.toString(),
        );
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final message = _extractMessage(error.response?.data);
        switch (statusCode) {
          case 400:
            return AppException(
              type: AppErrorType.validation,
              message: message ?? 'Validation failed. Please check your input.',
              code: '400',
            );
          case 401:
            return AppException(
              type: AppErrorType.unauthorized,
              message:
                  message ?? 'Your session has expired. Please log in again.',
              code: '401',
            );
          case 403:
            return AppException(
              type: AppErrorType.forbidden,
              message:
                  message ??
                  'You do not have permission to perform this action.',
              code: '403',
            );
          case 404:
            return AppException(
              type: AppErrorType.server,
              message: message ?? 'The requested resource was not found.',
              code: '404',
            );
          case 429:
            return AppException(
              type: AppErrorType.server,
              message: 'Too many requests. Please wait a moment and try again.',
              code: '429',
            );
          default:
            return AppException(
              type: AppErrorType.server,
              message:
                  message ??
                  'Something went wrong on our end. Please try again later.',
              code: statusCode?.toString(),
            );
        }
      case DioExceptionType.cancel:
        return AppException(
          type: AppErrorType.unknown,
          message: 'The request was cancelled.',
        );
      case DioExceptionType.unknown:
        return AppException(
          type: AppErrorType.noInternet,
          message: 'No internet connection. Please check your network.',
        );
      case DioExceptionType.badCertificate:
        return AppException(
          type: AppErrorType.unknown,
          message: 'A secure connection could not be established.',
          code: error.response?.statusCode.toString(),
        );
      case DioExceptionType.transformTimeout:
        return AppException(
          type: AppErrorType.timeout,
          message: 'The response took too long to process. Please try again.',
          code: error.response?.statusCode.toString(),
        );
    }
  }

  static String? _extractMessage(dynamic data) {
    if (data == null) return null;
    if (data is String) return data;
    if (data is Map) {
      for (final key in ['message', 'msg', 'error', 'details', 'detail']) {
        final value = data[key];
        if (value is String && value.isNotEmpty) return value;
        if (value is List && value.isNotEmpty && value.first is String) {
          return value.first as String;
        }
      }
    }
    return null;
  }

  @override
  String toString() => 'AppException(${type.name}): $message';
}
