import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/models.dart';
import '../data/subscription_api.dart';

final subscriptionApiProvider = Provider<SubscriptionApi>(
  (ref) => SubscriptionApi(ref.watch(dioProvider)),
);

final plansProvider = FutureProvider<List<PlanDto>>(
  (ref) => ref.watch(subscriptionApiProvider).plans(),
);

/// Current subscription; `null` data = no subscription.
class SubscriptionController
    extends StateNotifier<AsyncValue<SubscriptionDto?>> {
  SubscriptionController(this.ref) : super(const AsyncValue.loading()) {
    load();
  }

  final Ref ref;

  SubscriptionApi get _api => ref.read(subscriptionApiProvider);

  Future<void> load() async {
    state = await AsyncValue.guard(_api.current);
  }

  /// Silent refresh keeping previous data (for QR polling).
  Future<SubscriptionDto?> refreshSilently() async {
    try {
      final sub = await _api.current();
      state = AsyncValue.data(sub);
      return sub;
    } catch (_) {
      return state.valueOrNull;
    }
  }

  /// MOCK checkout: instant success → reload.
  Future<void> checkout(String planId) async {
    await _api.checkout(planId);
    await load();
  }

  Future<void> setAutoRenew(bool enabled) async {
    final prev = state.valueOrNull;
    await _api.setAutoRenew(enabled);
    if (prev != null) await load();
  }
}

final subscriptionProvider = StateNotifierProvider<SubscriptionController,
    AsyncValue<SubscriptionDto?>>(SubscriptionController.new);

final statsProvider = FutureProvider.autoDispose<StatsDto>(
  (ref) => ref.watch(subscriptionApiProvider).stats(),
);

final redemptionsProvider = FutureProvider.autoDispose<List<RedemptionDto>>(
  (ref) => ref.watch(subscriptionApiProvider).redemptions(size: 30),
);
