import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/models.dart';

/// GET /barista/redemptions/today.
final todayShiftProvider = FutureProvider.autoDispose<TodayShift>((ref) async {
  final api = ref.watch(apiClientProvider);
  try {
    final res = await api.dio.get<dynamic>('/barista/redemptions/today');
    return TodayShift.fromResponse(res.data);
  } on Object catch (e) {
    throw toApiException(e);
  }
});
