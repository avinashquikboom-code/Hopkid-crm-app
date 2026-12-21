import 'package:dio/dio.dart';
import '../storage/secure_storage_service.dart';

class DioClient {
  static const String defaultBaseUrl = String.fromEnvironment(
    'HOPKID_API_URL',
    defaultValue: 'https://api.hopkid.hariharibol.com/api/v1/crm',
  );

  static Dio create({void Function()? onUnauthorized}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: defaultBaseUrl,
        connectTimeout: const Duration(seconds: 6),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await SecureStorageService.readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (err, handler) async {
          if (err.response?.statusCode == 401) {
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
