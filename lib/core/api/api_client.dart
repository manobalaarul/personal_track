import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';

import '../storage/secure_storage_service.dart';
import 'api_constants.dart';
import 'api_interceptor.dart';

class ApiClient {
  late final Dio dio;

  ApiClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        responseType: ResponseType.json,
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(_DioLoggerInterceptor());
    }

    // NOTE:
    // Your `baseUrl` is an HTTPS IP address (likely an internal server) and
    // you’re seeing CERTIFICATE_VERIFY_FAILED. In debug builds we relax TLS
    // verification for that host to unblock local/dev testing.
    //
    // DO NOT rely on this for production. Fix the server certificate chain or
    // implement certificate pinning for release builds.
    if (kDebugMode) {
      final uri = Uri.tryParse(ApiConstants.baseUrl);
      final allowedHost = uri?.host;

      dio.httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () {
          final client = HttpClient();
          client.badCertificateCallback = (cert, host, port) {
            if (allowedHost == null) return false;
            return host == allowedHost;
          };
          return client;
        },
      );
    }

    dio.interceptors.add(ApiInterceptor(SecureStorageService()));
  }
}

class _DioLoggerInterceptor extends Interceptor {
  static const _redacted = '***REDACTED***';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final headers = Map<String, dynamic>.from(options.headers);
    if (headers.containsKey(ApiConstants.authHeader)) {
      headers[ApiConstants.authHeader] = _redacted;
    }

    debugPrint(
      '[DIO][REQ] ${options.method} ${options.baseUrl}${options.path}\n'
      'Query: ${options.queryParameters}\n'
      'Headers: $headers\n'
      'Body: ${options.data}',
    );

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    debugPrint(
      '[DIO][RES] ${response.statusCode} ${response.requestOptions.method} '
      '${response.requestOptions.baseUrl}${response.requestOptions.path}\n'
      'Data: ${response.data}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugPrint(
      '[DIO][ERR] ${err.type} ${err.requestOptions.method} '
      '${err.requestOptions.baseUrl}${err.requestOptions.path}\n'
      'Message: ${err.message}\n'
      'Response: ${err.response?.statusCode} ${err.response?.data}',
    );
    handler.next(err);
  }
}
