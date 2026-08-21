import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/error_localizer.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/models.dart';
import '../providers/subscription_providers.dart';
import 'subscription_tab.dart';

/// Opens the mock checkout bottom sheet for [plan].
void openCheckout(BuildContext context, PlanDto plan) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => CheckoutSheet(plan: plan),
  );
}

class CheckoutSheet extends ConsumerStatefulWidget {
  const CheckoutSheet({super.key, required this.plan});

  final PlanDto plan;

  @override
  ConsumerState<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends ConsumerState<CheckoutSheet> {
  bool _paying = false;
  bool _success = false;

  Future<void> _pay() async {
    setState(() => _paying = true);
    try {
      await ref
          .read(subscriptionProvider.notifier)
          .checkout(widget.plan.id);
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      setState(() {
        _paying = false;
        _success = true;
      });
      await Future<void>.delayed(const Duration(milliseconds: 2100));
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() => _paying = false);
        showErrorSnack(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final plan = widget.plan;

    return SafeArea(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _success
            ? _SuccessView(key: const ValueKey('success'), l10n: l10n)
            : Padding(
                key: const ValueKey('checkout'),
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.borderStrong,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(l10n.checkoutTitle, style: AppText.heading(size: 24)),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: cardDecoration(radius: 16),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 40,
                            decoration: BoxDecoration(
                              color: plan.color,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(plan.name,
                                    style: AppText.heading(size: 18)),
                                Text(
                                  l10n.coffeesPerMonth(plan.coffeesPerMonth),
                                  style: AppText.body(
                                      color: AppColors.muted, size: 12),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${formatPrice(context, plan.priceKzt)} ₸',
                            style: AppText.heading(
                                size: 20, color: AppColors.amber),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.info_outline_rounded,
                            size: 16, color: AppColors.muted),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.checkoutMockNote,
                            style: AppText.body(
                                color: AppColors.muted, size: 12),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: PrimaryButton(
                        label: l10n
                            .checkoutPay(formatPrice(context, plan.priceKzt)),
                        loading: _paying,
                        onPressed: _pay,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  const _SuccessView({super.key, required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutBack,
            builder: (context, t, _) => Transform.scale(
              scale: t,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.green.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.green, width: 2),
                ),
                child: const Icon(Icons.check_rounded,
                    size: 52, color: AppColors.green),
              ),
            ),
          ),
          const SizedBox(height: 24),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOut,
            builder: (context, t, child) => Opacity(
              opacity: t,
              child: Transform.translate(
                  offset: Offset(0, 16 * (1 - t)), child: child),
            ),
            child: Column(
              children: [
                Text(l10n.checkoutSuccessTitle,
                    style: AppText.heading(size: 24)),
                const SizedBox(height: 8),
                Text(l10n.checkoutSuccessBody,
                    style:
                        AppText.body(color: AppColors.muted, size: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
