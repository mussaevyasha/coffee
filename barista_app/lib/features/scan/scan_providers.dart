import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/models.dart';

class ScanRepository {
  ScanRepository(this._api);

  final ApiClient _api;

  /// POST /barista/scan {qrToken}.
  Future<ScanResult> scan(String qrToken) async {
    try {
      final res = await _api.dio.post<Map<String, dynamic>>(
        '/barista/scan',
        data: {'qrToken': qrToken},
      );
      return ScanResult.fromJson(res.data ?? const {});
    } on Object catch (e) {
      throw toApiException(e);
    }
  }

  /// POST /barista/redemptions/{id}/confirm {menuItemId}.
  Future<ConfirmResult> confirm({
    required String redemptionId,
    required String menuItemId,
  }) async {
    try {
      final res = await _api.dio.post<Map<String, dynamic>>(
        '/barista/redemptions/$redemptionId/confirm',
        data: {'menuItemId': menuItemId},
      );
      return ConfirmResult.fromJson(res.data ?? const {});
    } on Object catch (e) {
      throw toApiException(e);
    }
  }

  /// POST /barista/redemptions/{id}/cancel — best effort.
  Future<void> cancel(String redemptionId) async {
    try {
      await _api.dio.post<void>('/barista/redemptions/$redemptionId/cancel');
    } on Object {
      // The backend expires the PENDING redemption itself after 2 min.
    }
  }
}

final scanRepositoryProvider = Provider<ScanRepository>(
  (ref) => ScanRepository(ref.watch(apiClientProvider)),
);
