import 'package:dio/dio.dart';
import 'package:client/core/network/dio_client.dart';

/// Attaches the access token to outgoing requests and handles 401 responses
/// by refreshing the token and retrying the request once.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._client);

  final DioClient _client;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _client.accessTokenProvider?.call();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    return handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final isUnauthorized = err.response?.statusCode == 401;
    final alreadyRetried = err.requestOptions.extra['_retry401'] == true;

    if (isUnauthorized && !alreadyRetried && _client.onRefreshToken != null) {
      try {
        final request = err.requestOptions..extra['_retry401'] = true;

        await _client.onRefreshToken!.call();

        final token = _client.accessTokenProvider?.call();
        if (token != null && token.isNotEmpty) {
          request.headers['Authorization'] = 'Bearer $token';
          try {
            final response = await _client.dio.fetch(request);
            return handler.resolve(response);
          } on DioException {
            // fall through to auth failure
          }
        }
      } catch (_) {
        // refresh failed
      }
      await _client.onAuthFailure!.call();
      return handler.reject(err);
    }

    if (isUnauthorized && _client.onAuthFailure != null) {
      await _client.onAuthFailure!.call();
    }

    return handler.reject(err);
  }
}
