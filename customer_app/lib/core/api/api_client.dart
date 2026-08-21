import 'package:dio/dio.dart';

import '../config.dart';
import '../storage.dart';

/// Error thrown for backend business errors:
/// `{ "code": "SUBSCRIPTION_EXPIRED", "message": "...", "status": 409 }`.
class ApiException implements Exception {
  ApiException({this.code, this.message, this.status});

  final String? code;
  final String? message;
  final int? status;

  bool get isNetwork => status == null;

  static ApiException from(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        return ApiException(
          code: data['code'] as String?,
          message: data['message'] as String?,
          status: error.response?.statusCode,
        );
      }
      return ApiException(status: error.response?.statusCode);
    }
    return ApiException();
  }

  @override
  String toString() => 'ApiException(code: $code, status: $status)';
}

/// Dio client with auth interceptor: attaches the access token and
/// `Accept-Language`; on 401 refreshes the token once and retries; if the
/// refresh fails, triggers [onSessionExpired] (logout to auth screen).
class ApiClient {
  ApiClient({
    required this.tokens,
    required String Function() localeProvider,
    void Function()? onSessionExpired,
  }) {
    dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        options.headers['Accept-Language'] = localeProvider();
        final isPublicAuth = options.path.startsWith('/auth/');
        if (!isPublicAuth) {
          final access = await tokens.accessToken;
          if (access != null) {
            options.headers['Authorization'] = 'Bearer $access';
          }
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final response = error.response;
        final isAuthPath =
            error.requestOptions.path.startsWith('/auth/');
        if (response?.statusCode == 401 &&
            !isAuthPath &&
            error.requestOptions.extra['retried'] != true) {
          final refreshed = await _refresh();
          if (refreshed) {
            try {
              final opts = error.requestOptions..extra['retried'] = true;
              final clone = await dio.fetch<dynamic>(opts);
              return handler.resolve(clone);
            } on DioException catch (e) {
              return handler.next(e);
            }
          } else {
            await tokens.clear();
            onSessionExpired?.call();
          }
        }
        handler.next(error);
      },
    ));
  }

  late final Dio dio;
  final TokenStorage tokens;

  Future<bool>? _refreshing;

  Future<bool> _refresh() {
    // Single-flight: concurrent 401s share one refresh call.
    return _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);
  }

  Future<bool> _doRefresh() async {
    final refresh = await tokens.refreshToken;
    if (refresh == null) return false;
    try {
      // Fresh Dio: skips interceptors to avoid recursion.
      final raw = Dio(BaseOptions(baseUrl: ApiConfig.baseUrl));
      final res = await raw.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refreshToken': refresh},
      );
      final data = res.data;
      if (data == null) return false;
      await tokens.saveTokens(
        access: data['accessToken'] as String,
        refresh: data['refreshToken'] as String,
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
