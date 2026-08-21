import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/api/error_localizer.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/models.dart';
import '../providers/subscription_providers.dart';
import 'checkout_sheet.dart';

String formatPrice(BuildContext context, int price) =>
    NumberFormat.decimalPattern(
            Localizations.localeOf(context).languageCode)
        .format(price);

class SubscriptionTab extends ConsumerWidget {
  const SubscriptionTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sub = ref.watch(subscriptionProvider);
    final plans = ref.watch(plansProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.amber,
          backgroundColor: AppColors.surface,
          onRefresh: () async {
            await ref.read(subscriptionProvider.notifier).load();
            ref.invalidate(plansProvider);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
            children: [
              Text(l10n.subOverline,
                  style: AppText.overline(letterSpacing: 0.5)),
              Text(l10n.subTitle, style: AppText.heading(size: 24)),
              const SizedBox(height: 16),
              sub.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => _RetryCard(
                  message: localizeApiError(l10n, e),
                  onRetry: () =>
                      ref.read(subscriptionProvider.notifier).load(),
                ),
                data: (current) => current == null
                    ? const _NoSubscriptionCard()
                    : _CurrentSubscriptionCard(sub: current),
              ),
              const SizedBox(height: 24),
              Text(l10n.subPlansTitle, style: AppText.heading(size: 20)),
              const SizedBox(height: 12),
              plans.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => _RetryCard(
                  message: localizeApiError(l10n, e),
                  onRetry: () => ref.invalidate(plansProvider),
                ),
                data: (list) => Column(
                  children: [
                    for (final plan in list) ...[
                      _PlanCard(
                        plan: plan,
                        isCurrent:
                            sub.valueOrNull?.plan.id == plan.id &&
                                (sub.valueOrNull?.isActive ?? false),
                        hasActive: sub.valueOrNull != null,
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RetryCard extends StatelessWidget {
  const _RetryCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: cardDecoration(),
      child: Column(
        children: [
          Text(message,
              textAlign: TextAlign.center,
              style: AppText.body(color: AppColors.muted, size: 14)),
          TextButton(
            onPressed: onRetry,
            child: Text(l10n.actionRetry,
                style: AppText.body(
                    color: AppColors.amber, weight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _NoSubscriptionCard extends StatelessWidget {
  const _NoSubscriptionCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: cardDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surface, AppColors.border],
        ),
      ),
      child: Column(
        children: [
          const Text('☕', style: TextStyle(fontSize: 44)),
          const SizedBox(height: 12),
          Text(l10n.subNoneTitle,
              style: AppText.heading(size: 20),
              textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            l10n.subNoneBody,
            textAlign: TextAlign.center,
            style: AppText.body(color: AppColors.muted, size: 14, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _CurrentSubscriptionCard extends ConsumerWidget {
  const _CurrentSubscriptionCard({required this.sub});

  final SubscriptionDto sub;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final progress =
        sub.coffeesTotal == 0 ? 0.0 : sub.coffeesUsed / sub.coffeesTotal;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: cardDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surface, AppColors.border],
        ),
        borderColor: const Color(0x44D47C3A),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.subActive,
                    style: AppText.overline(letterSpacing: 0.5)),
              ),
              if (sub.plan.badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: sub.plan.color,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    sub.plan.badge!,
                    style: AppText.body(
                        color: Colors.white,
                        size: 10,
                        weight: FontWeight.w700),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sub.plan.name, style: AppText.heading(size: 24)),
                    const SizedBox(height: 2),
                    Text(
                      l10n.coffeesPerMonth(sub.plan.coffeesPerMonth),
                      style: AppText.body(color: AppColors.muted, size: 13),
                    ),
                    if (sub.periodEnd != null)
                      Text(
                        l10n.subValidUntil(DateFormat.yMMMMd(locale)
                            .format(sub.periodEnd!)),
                        style:
                            AppText.body(color: AppColors.muted, size: 13),
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${formatPrice(context, sub.plan.priceKzt)} ₸',
                    style: AppText.heading(size: 22, color: AppColors.amber),
                  ),
                  Text(l10n.pricePerMonth,
                      style: AppText.body(
                          color: AppColors.borderStrong, size: 11)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOut,
              builder: (context, t, _) => LinearProgressIndicator(
                value: t,
                minHeight: 6,
                backgroundColor: const Color(0x441A0F0A),
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.amber),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.usedOfTotal(sub.coffeesUsed, sub.coffeesTotal),
            style: AppText.body(color: AppColors.borderStrong, size: 11),
          ),
          const SizedBox(height: 16),
          // Auto-renew switch.
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.autoRenew,
                        style: AppText.body(
                            size: 14, weight: FontWeight.w600)),
                    Text(l10n.autoRenewBody,
                        style: AppText.body(
                            color: AppColors.muted, size: 12)),
                  ],
                ),
              ),
              Switch(
                value: sub.autoRenew,
                onChanged: (v) async {
                  try {
                    await ref
                        .read(subscriptionProvider.notifier)
                        .setAutoRenew(v);
                  } catch (e) {
                    if (context.mounted) showErrorSnack(context, e);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              label: l10n.subExtend,
              onPressed: () => openCheckout(context, sub.plan),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.isCurrent,
    required this.hasActive,
  });

  final PlanDto plan;
  final bool isCurrent;
  final bool hasActive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: () => openCheckout(context, plan),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isCurrent ? AppColors.surface : AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCurrent ? plan.color : AppColors.border,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 44,
              decoration: BoxDecoration(
                color: plan.color,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(plan.name, style: AppText.heading(size: 18)),
                      if (plan.badge != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: plan.color.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            plan.badge!,
                            style: AppText.body(
                                color: plan.color,
                                size: 10,
                                weight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(l10n.coffeesPerMonth(plan.coffeesPerMonth),
                      style: AppText.body(
                          color: AppColors.muted, size: 12)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${formatPrice(context, plan.priceKzt)} ₸',
                  style: AppText.body(
                      color: plan.color,
                      size: 16,
                      weight: FontWeight.w700),
                ),
                Text(l10n.pricePerMonth,
                    style: AppText.body(
                        color: AppColors.borderStrong, size: 11)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
