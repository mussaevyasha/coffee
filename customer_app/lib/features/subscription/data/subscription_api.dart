import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import 'models.dart';

class SubscriptionApi {
  SubscriptionApi(this._dio);

  final Dio _dio;

  Future<List<PlanDto>> plans() async {
    final res = await _dio.get<List<dynamic>>('/plans');
    return res.data!
        .map((e) => PlanDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Returns null when the backend answers 404 NO_SUBSCRIPTION.
  Future<SubscriptionDto?> current() async {
    try {
      final res =
          await _dio.get<Map<String, dynamic>>('/subscriptions/current');
      return SubscriptionDto.fromJson(res.data!);
    } on DioException catch (e) {
      final apiError = ApiException.from(e);
      if (apiError.status == 404 ||
          apiError.code == 'NO_SUBSCRIPTION') {
        return null;
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> checkout(String planId,
      {String provider = 'MOCK'}) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/subscriptions/checkout',
      data: {'planId': planId, 'provider': provider},
    );
    return res.data ?? const {};
  }

  Future<void> setAutoRenew(bool enabled) => _dio
      .post<void>('/subscriptions/auto-renew', data: {'enabled': enabled});

  Future<List<RedemptionDto>> redemptions({int page = 0, int size = 20}) async {
    final res = await _dio.get<dynamic>(
      '/redemptions',
      queryParameters: {'page': page, 'size': size},
    );
    // Accept both a raw array and a Spring page object.
    final data = res.data;
    final list = data is List
        ? data
        : (data is Map ? (data['content'] as List<dynamic>? ?? []) : []);
    return list
        .map((e) => RedemptionDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<StatsDto> stats() async {
    final res = await _dio.get<Map<String, dynamic>>('/stats');
    return StatsDto.fromJson(res.data!);
  }

  Future<QrTokenDto> qrCurrent() async {
    final res = await _dio.get<Map<String, dynamic>>('/qr/current');
    return QrTokenDto.fromJson(res.data!);
  }
}
