import 'package:brewclub_barista/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../core/api_client.dart';
import '../../core/error_l10n.dart';
import '../../core/models.dart';
import '../../core/theme.dart';
import 'shift_providers.dart';

/// Tab 1 «Смена»: today's redemption counter + live list, pull-to-refresh.
class ShiftScreen extends ConsumerWidget {
  const ShiftScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final shift = ref.watch(todayShiftProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.shiftTitle)),
      body: RefreshIndicator(
        color: BaristaColors.amber,
        onRefresh: () => ref.refresh(todayShiftProvider.future),
        child: shift.when(
          skipLoadingOnRefresh: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => _ErrorState(
            message: localizedErrorMessage(l10n, toApiException(e)),
            onRetry: () => ref.invalidate(todayShiftProvider),
          ),
          data: (data) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
            children: [
              _TodayCounter(count: data.totalToday),
              const SizedBox(height: 20),
              if (data.redemptions.isEmpty)
                _EmptyState(l10n: l10n)
              else
                ...data.redemptions.map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _RedemptionTile(redemption: r),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayCounter extends StatelessWidget {
  const _TodayCounter({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: BaristaColors.espresso,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: BaristaColors.espresso.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.todayCount.toUpperCase(),
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w600,
                    color: BaristaColors.muted,
                  ),
                ),
                const SizedBox(height: 8),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: count.toDouble()),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => Text(
                    value.round().toString(),
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 52,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFF5EDD8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: BaristaColors.amber.withValues(alpha: 0.18),
            ),
            child: const Icon(
              Icons.local_cafe,
              color: BaristaColors.amber,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }
}

class _RedemptionTile extends StatelessWidget {
  const _RedemptionTile({required this.redemption});

  final TodayRedemption redemption;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (statusLabel, statusColor) = switch (redemption.status) {
      'CONFIRMED' => (l10n.statusConfirmed, BaristaColors.green),
      'PENDING' => (l10n.statusPending, BaristaColors.amber),
      'CANCELLED' => (l10n.statusCancelled, BaristaColors.red),
      'EXPIRED' => (l10n.statusExpired, BaristaColors.muted),
      _ => (redemption.status, BaristaColors.muted),
    };
    final time = redemption.confirmedAt != null
        ? DateFormat.Hm().format(redemption.confirmedAt!)
        : '—';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: BaristaColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: BaristaColors.border, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: BaristaColors.bg,
              border: Border.all(color: BaristaColors.border),
            ),
            alignment: Alignment.center,
            child: Text(
              redemption.customerName.isNotEmpty
                  ? redemption.customerName.characters.first.toUpperCase()
                  : '☕',
              style: GoogleFonts.playfairDisplay(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: BaristaColors.espresso,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  redemption.customerName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  redemption.menuItemName,
                  style: const TextStyle(
                    color: BaristaColors.muted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                time,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          const Icon(Icons.qr_code_scanner,
              size: 56, color: BaristaColors.muted),
          const SizedBox(height: 16),
          Text(
            l10n.shiftEmpty,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.shiftEmptyHint,
            style: const TextStyle(color: BaristaColors.muted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 60),
        const Icon(Icons.wifi_off, size: 48, color: BaristaColors.muted),
        const SizedBox(height: 16),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: BaristaColors.muted),
        ),
        const SizedBox(height: 20),
        Center(
          child: TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.retryButton),
          ),
        ),
      ],
    );
  }
}
