import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config.dart';
import 'storage.dart';

/// Structured backend error (SPEC.md §1.2): `{code, message, status}`.
class ApiException implements Exception {
  const ApiException({required this.code, this.message, this.status});

  /// e.g. QR_EXPIRED, DAILY_LIMIT_REACHED, NETWORK_ERROR, UNKNOWN.
  final String code;
  final String? message;
  final int? status;

  bool get isNetwork => code == 'NETWORK_ERROR';

  @override
  String toString() => 'ApiException($code, $status, $message)';
}

/// Converts any thrown object into an [ApiException].
ApiException toApiException(Object error) {
  if (error is ApiException) return error;
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map<String, dynamic> && data['code'] is String) {
      return ApiException(
        code: data['code'] as String,
        message: data['message'] as String?,
        status: error.response?.statusCode,
      );
    }
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const ApiException(code: 'NETWORK_ERROR');
      default:
        return ApiException(
          code: 'UNKNOWN',
          status: error.response?.statusCode,
        );
    }
  }
  return const ApiException(code: 'UNKNOWN');
}

/// Called by the interceptor when the refresh flow fails — logs the user out.
typedef SessionExpiredCallback = void Function();

class ApiClient {
  ApiClient(this._storage, {SessionExpiredCallback? onSessionExpired})
      : _onSessionExpired = onSessionExpired {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Accept': 'application/json'},
      ),
    );
    dio.interceptors.add(
      QueuedInterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _storage.accessToken;
          if (token != null && options.headers['Authorization'] == null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          options.headers['Accept-Language'] = localeCode;
          handler.next(options);
        },
        onError: (error, handler) async {
          final status = error.response?.statusCode;
          final path = error.requestOptions.path;
          final isAuthCall = path.contains('/barista/auth/');
          if (status == 401 && !isAuthCall) {
            final retried = await _refreshAndRetry(error.requestOptions);
            if (retried != null) {
              handler.resolve(retried);
              return;
            }
            _onSessionExpired?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  late final Dio dio;
  final AppStorage _storage;
  final SessionExpiredCallback? _onSessionExpired;

  /// Current UI locale, sent as Accept-Language. Updated by the app shell.
  String localeCode = 'ru';

  Future<Response<dynamic>?> _refreshAndRetry(RequestOptions failed) async {
    final refreshToken = await _storage.readRefreshToken();
    if (refreshToken == null) return null;
    try {
      // Bare client: no interceptors, so a 401 here cannot recurse.
      final bare = Dio(BaseOptions(baseUrl: ApiConfig.baseUrl));
      final res = await bare.post<Map<String, dynamic>>(
        '/barista/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final body = res.data;
      final access = body?['accessToken'] as String?;
      final newRefresh = body?['refreshToken'] as String?;
      if (access == null || newRefresh == null) return null;
      await _storage.saveTokens(access: access, refresh: newRefresh);
      final opts = failed;
      opts.headers['Authorization'] = 'Bearer $access';
      return await dio.fetch<dynamic>(opts);
    } on DioException {
      return null;
    }
  }
}

/// Overridden in main() so the session-expired callback can reach the auth
/// controller without a circular dependency.
final apiClientProvider = Provider<ApiClient>(
  (ref) => throw UnimplementedError('apiClientProvider must be overridden'),
);
