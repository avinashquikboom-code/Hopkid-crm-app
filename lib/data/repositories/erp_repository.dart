import 'package:dio/dio.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/secure_storage_service.dart';

/// Live CRM API repository for Hopkid CRM Flutter Mobile App.
class ErpRepository {
  final Dio _dio;

  ErpRepository({void Function()? onUnauthorized})
      : _dio = DioClient.create(onUnauthorized: onUnauthorized);

  String _extractError(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      return data['error']?.toString() ??
          data['message']?.toString() ??
          'Request failed (${e.response?.statusCode ?? 'network error'})';
    }
    return e.message ?? 'Network error';
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    if (username.trim().isEmpty || password.isEmpty) {
      throw Exception('Username and password are required');
    }
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {
          'username': username.trim(),
          'password': password,
          'deviceName': 'Hopkid CRM Flutter App',
        },
      );
      final data = Map<String, dynamic>.from(res.data ?? {});
      final token = data['token']?.toString();
      if (token == null || token.isEmpty) {
        throw Exception('Missing access token from CRM server');
      }
      await SecureStorageService.saveToken(token);
      return data;
    } on DioException catch (e) {
      throw Exception(_extractError(e));
    }
  }

  Future<Map<String, dynamic>> fetchMe() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/auth/me');
      return Map<String, dynamic>.from(res.data ?? {});
    } on DioException catch (e) {
      throw Exception(_extractError(e));
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post<dynamic>('/auth/logout');
    } catch (_) {}
    await SecureStorageService.clearToken();
  }

  Future<Map<String, dynamic>> getDashboardSummary({
    required String financialYear,
    int? branchId,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/dashboard/summary',
        queryParameters: {
          'financialYear': financialYear,
          'branchId': ?branchId,
        },
      );
      final raw = Map<String, dynamic>.from(res.data ?? {});
      final trend = (raw['salesTrend'] as List? ?? [])
          .map((e) => {
                'label': (e as Map)['label'] ?? e['date'] ?? '',
                'sales': e['sales'] ?? 0,
              })
          .toList();
      final palette = [0xFF3BA38B, 0xFF057A70, 0xFFFABF14, 0xFFA7144C];
      var idx = 0;
      final breakdown = (raw['paymentBreakdown'] as List? ?? []).map((e) {
        final m = Map<String, dynamic>.from(e as Map);
        final color = m['color'] ?? palette[idx % palette.length];
        idx++;
        return {
          'mode': m['mode'] ?? m['name'] ?? 'CASH',
          'amount': m['amount'] ?? m['value'] ?? 0,
          'color': color,
        };
      }).toList();
      return {
        ...raw,
        'salesTrend': trend,
        'paymentBreakdown': breakdown,
      };
    } on DioException catch (e) {
      throw Exception(_extractError(e));
    }
  }

  Future<Map<String, dynamic>> listRecords(
    String endpoint, {
    String? search,
    String? active,
    int page = 1,
    int pageSize = 20,
    Map<String, dynamic>? extraQuery,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        endpoint,
        queryParameters: {
          'page': page,
          'pageSize': pageSize,
          if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
          if (active != null && active.isNotEmpty) 'active': active,
          ...?extraQuery,
        },
      );
      return Map<String, dynamic>.from(res.data ?? {});
    } on DioException catch (e) {
      throw Exception(_extractError(e));
    }
  }

  Future<Map<String, dynamic>> createRecord(String endpoint, Map<String, dynamic> body) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(endpoint, data: body);
      return Map<String, dynamic>.from(res.data ?? {});
    } on DioException catch (e) {
      throw Exception(_extractError(e));
    }
  }

  Future<Map<String, dynamic>> updateRecord(String endpoint, int id, Map<String, dynamic> body) async {
    try {
      final res = await _dio.put<Map<String, dynamic>>('$endpoint/$id', data: body);
      return Map<String, dynamic>.from(res.data ?? {});
    } on DioException catch (e) {
      throw Exception(_extractError(e));
    }
  }

  Future<void> toggleStatus(String endpoint, int id, int nextActive) async {
    try {
      await _dio.patch<dynamic>('$endpoint/$id/status', data: {'active': nextActive});
    } on DioException catch (e) {
      throw Exception(_extractError(e));
    }
  }

  Future<void> deleteRecord(String endpoint, int id) async {
    try {
      await _dio.delete<dynamic>('$endpoint/$id');
    } on DioException catch (e) {
      throw Exception(_extractError(e));
    }
  }

  Future<Map<String, dynamic>> getRecordDetails(String endpoint) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(endpoint);
      return Map<String, dynamic>.from(res.data ?? {});
    } on DioException catch (e) {
      throw Exception(_extractError(e));
    }
  }

  Future<Map<String, dynamic>> postAction(String endpoint, Map<String, dynamic> body) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(endpoint, data: body);
      return Map<String, dynamic>.from(res.data ?? {});
    } on DioException catch (e) {
      throw Exception(_extractError(e));
    }
  }

  Future<Map<String, dynamic>> patchAction(String endpoint, Map<String, dynamic> body) async {
    try {
      final res = await _dio.patch<Map<String, dynamic>>(endpoint, data: body);
      return Map<String, dynamic>.from(res.data ?? {});
    } on DioException catch (e) {
      throw Exception(_extractError(e));
    }
  }

  Future<Map<String, dynamic>> putAction(String endpoint, Map<String, dynamic> body) async {
    try {
      final res = await _dio.put<Map<String, dynamic>>(endpoint, data: body);
      return Map<String, dynamic>.from(res.data ?? {});
    } on DioException catch (e) {
      throw Exception(_extractError(e));
    }
  }
}
