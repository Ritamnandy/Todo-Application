import 'package:client/core/network/interceptors/auth_interceptor.dart';
import 'package:client/core/network/interceptors/logging_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:client/core/errors/app_exception.dart';

/// Supplies the current access token to the HTTP client.
typedef AccessTokenProvider = String? Function();

/// Refreshes the access token (e.g. via the refresh token endpoint).
typedef AuthRefreshHandler = Future<void> Function();

/// Notifies the application that authentication has failed (e.g. logout).
typedef AuthFailureHandler = Future<void> Function();

/// Centralized HTTP client built on [Dio].
///
/// All API communication goes through this class. UI widgets never call the
/// network directly. Auth concerns (headers, 401 handling, refresh, logout)
/// are handled centrally by the [AuthInterceptor].
class DioClient {
  DioClient({required String baseUrl}) : _dio = Dio() {
    _dio.options
      ..baseUrl = baseUrl
      ..connectTimeout = const Duration(seconds: 30)
      ..receiveTimeout = const Duration(seconds: 30)
      ..headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

    _dio.interceptors.addAll([
      AuthInterceptor(this),
      const LoggingInterceptor(),
    ]);
  }

  final Dio _dio;

  /// Called on every request to attach the access token.
  AccessTokenProvider? accessTokenProvider;

  /// Called on 401 responses to refresh the access token.
  AuthRefreshHandler? onRefreshToken;

  /// Called when authentication can no longer be recovered (logout).
  AuthFailureHandler? onAuthFailure;

  /// Wires auth callbacks once the [AuthProvider] is available. This breaks
  /// the circular dependency between the core and feature layers.
  void setAuthHandlers({
    AccessTokenProvider? accessTokenProvider,
    AuthRefreshHandler? onRefreshToken,
    AuthFailureHandler? onAuthFailure,
  }) {
    this.accessTokenProvider = accessTokenProvider ?? this.accessTokenProvider;
    this.onRefreshToken = onRefreshToken ?? this.onRefreshToken;
    this.onAuthFailure = onAuthFailure ?? this.onAuthFailure;
  }

  /// The underlying [Dio] instance (exposed for service-layer use).
  Dio get dio => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    dynamic data,
  }) => _request<T>(
    'GET',
    path,
    queryParameters: queryParameters,
    options: options,
    cancelToken: cancelToken,
    data: data,
  );

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _request<T>(
    'POST',
    path,
    data: data,
    queryParameters: queryParameters,
    options: options,
    cancelToken: cancelToken,
  );

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _request<T>(
    'PATCH',
    path,
    data: data,
    queryParameters: queryParameters,
    options: options,
    cancelToken: cancelToken,
  );

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _request<T>(
    'PUT',
    path,
    data: data,
    queryParameters: queryParameters,
    options: options,
    cancelToken: cancelToken,
  );

  Future<Response<T>> delete<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    dynamic data,
  }) => _request<T>(
    'DELETE',
    path,
    queryParameters: queryParameters,
    options: options,
    cancelToken: cancelToken,
    data: data,
  );

  Future<Response<T>> _request<T>(
    String method,
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final requestOptions =
          options?.copyWith(method: method) ??
          Options(
            method: method,
            contentType: method == 'GET'
                ? null
                : data is FormData
                ? Headers.multipartFormDataContentType
                : 'application/json',
          );
      return await _dio.request<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: requestOptions,
        cancelToken: cancelToken,
      );
    } on DioException catch (error) {
      throw AppException.fromDioError(error);
    }
  }
}
