import 'dart:math';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../storage/secure_storage_service.dart';

class DioClient {
  static const String defaultBaseUrl = String.fromEnvironment(
    'HOPKID_API_URL',
    defaultValue: 'https://api.hopkid.hariharibol.com/api/v1/crm',
  );

  static Future<String?>? _refreshFuture;

  static String _generateRequestId() {
    final rand = Random.secure();
    final bytes = List<int>.generate(8, (_) => rand.nextInt(256));
    return 'mob-${bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join()}';
  }

  static void _logDiagnostic({
    required String method,
    required String path,
    required String requestId,
    int? status,
    int? durationMs,
    String? errorCategory,
  }) {
    if (!kDebugMode) return;
    // Never log authorization headers, tokens, passwords, or payment secrets.
    debugPrint(
      '[CRM_API] $method $path | req=$requestId | status=${status ?? 'ERR'} | ${durationMs ?? 0}ms${errorCategory != null ? ' | err=$errorCategory' : ''}',
    );
  }

  static Future<String?> _refreshAccessToken() async {
    final existing = _refreshFuture;
    if (existing != null) return existing;

    final future = () async {
      final refreshToken = await SecureStorageService.readRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) return null;
      try {
        final refreshDio = Dio(
          BaseOptions(
            baseUrl: defaultBaseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 12),
            headers: {
              'Content-Type': 'application/json',
              'X-Source-App': 'CRM_FLUTTER_APP',
            },
          ),
        );
        final res = await refreshDio.post<Map<String, dynamic>>(
          '/auth/refresh',
          data: {'refreshToken': refreshToken},
        );
        final newToken = res.data?['token']?.toString();
        final newRefresh = res.data?['refreshToken']?.toString();
        if (newToken == null || newToken.isEmpty) return null;
        await SecureStorageService.saveToken(
          newToken,
          refreshToken: newRefresh ?? refreshToken,
        );
        return newToken;
      } catch (_) {
        return null;
      }
    }();

    _refreshFuture = future;
    try {
      return await future;
    } finally {
      _refreshFuture = null;
    }
  }

  static Dio create({void Function()? onUnauthorized}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: defaultBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'X-Source-App': 'CRM_FLUTTER_APP',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final requestId = options.headers['X-Request-Id']?.toString() ?? _generateRequestId();
          options.headers['X-Request-Id'] = requestId;
          options.extra['startedAtMs'] = DateTime.now().millisecondsSinceEpoch;
          options.extra['requestId'] = requestId;

          final token = await SecureStorageService.readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          final started = response.requestOptions.extra['startedAtMs'] as int? ?? 0;
          final duration = started > 0 ? DateTime.now().millisecondsSinceEpoch - started : null;
          _logDiagnostic(
            method: response.requestOptions.method,
            path: response.requestOptions.path,
            requestId: response.requestOptions.extra['requestId']?.toString() ?? '-',
            status: response.statusCode,
            durationMs: duration,
          );
          handler.next(response);
        },
        onError: (err, handler) async {
          final opts = err.requestOptions;
          final started = opts.extra['startedAtMs'] as int? ?? 0;
          final duration = started > 0 ? DateTime.now().millisecondsSinceEpoch - started : null;
          final reqId = opts.extra['requestId']?.toString() ?? '-';
          final status = err.response?.statusCode;

          _logDiagnostic(
            method: opts.method,
            path: opts.path,
            requestId: reqId,
            status: status,
            durationMs: duration,
            errorCategory: err.type.name,
          );

          final isAuthEndpoint = opts.path.contains('/auth/login') ||
              opts.path.contains('/auth/refresh') ||
              opts.path.contains('/auth/store-login') ||
              opts.path.contains('/auth/logout');
          final alreadyRetried = opts.extra['retried'] == true;

          if (status == 401 && !isAuthEndpoint && !alreadyRetried) {
            final newToken = await _refreshAccessToken();
            if (newToken != null && newToken.isNotEmpty) {
              opts.extra['retried'] = true;
              opts.headers['Authorization'] = 'Bearer $newToken';
              try {
                final retryRes = await dio.fetch<dynamic>(opts);
                return handler.resolve(retryRes);
              } catch (retryErr) {
                if (retryErr is DioException) {
                  return handler.next(retryErr);
                }
              }
            }
            await SecureStorageService.clearToken();
            onUnauthorized?.call();
          } else if (status == 401 && !isAuthEndpoint) {
            await SecureStorageService.clearToken();
            onUnauthorized?.call();
          }

          handler.next(err);
        },
      ),
    );
    return dio;
  }
}
