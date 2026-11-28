import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Logs network requests and responses in debug mode only.
class LoggingInterceptor extends Interceptor {
  const LoggingInterceptor();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    assert(() {
      debugPrint('[DIO] ${options.method} ${options.uri}');
      return true;
    }());
    return handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    assert(() {
      debugPrint(
        '[DIO] ${response.requestOptions.method} ${response.requestOptions.uri} '
        '${response.statusCode}',
      );
      return true;
    }());
    return handler.next(response);
  }
}
