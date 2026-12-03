import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'dart:developer' as dev;

class AppLogInterceptor extends Interceptor {
  static const _sensitive = {
    'password',
    'access',
    'refresh',
    'accessToken',
    'refreshToken',
    'token',
  };

  dynamic _redact(dynamic data) {
    if (data is Map) {
      return data.map(
        (k, v) => MapEntry(k, _sensitive.contains(k) ? '***' : _redact(v)),
      );
    }
    return data;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      dev.log(
        '➡️ ${options.method} ${options.uri}\nbody: ${_redact(options.data)}',
        name: 'HTTP',
      );
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      dev.log(
        '✅ ${response.statusCode} ${response.requestOptions.uri}\n'
        'response: ${_redact(response.data)}',
        name: 'HTTP',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    dev.log(
      '❌ ${err.type.name} ${err.response?.statusCode} ${err.requestOptions.method} ${err.requestOptions.uri}\n'
      'response: ${_redact(err.response?.data)}\n'
      'location: ${err.response?.headers.value('location')}',
      name: 'HTTP',
      error: err.message,
    );
    handler.next(err);
  }
}
