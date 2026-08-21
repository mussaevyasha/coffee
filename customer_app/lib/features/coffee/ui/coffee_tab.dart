import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/api/error_localizer.dart';
import '../../../core/theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../subscription/data/models.dart';
import '../../subscription/providers/subscription_providers.dart';

class CoffeeTab extends ConsumerWidget {
  const CoffeeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sub = ref.watch(subscriptionProvider);
    final stats = ref.watch(statsProvider);
    final history = ref.watch(redemptionsProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.amber,
          backgroundColor: AppColors.surface,
          onRefresh: () async {
            await ref.read(subscriptionProvider.notifier).load();
            ref.invalidate(statsProvider);
            ref.invalidate(redemptionsProvider);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
            children: [
              Text(l10n.coffeeOverline,
                  style: AppText.overline(letterSpacing: 0.5)),
              Text(l10n.coffeeTitle, style: AppText.heading(size: 24)),
              const SizedBox(height: 8),
              sub.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Column(
                      children: [
                        Text(localizeApiError(l10n, e),
                            style: AppText.body(
                                color: AppColors.muted, size: 14)),
                        TextButton(
                          onPressed: () =>
                              ref.read(subscriptionProvider.notifier).load(),
                          child: Text(l10n.actionRetry,
                              style: AppText.body(color: AppColors.amber)),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (current) => Column(
                  children: [
                    _DonutCounter(
                      left: current?.coffeesLeft ?? 0,
                      total: current?.coffeesTotal ?? 0,
                      l10n: l10n,
                    ),
                    const SizedBox(height: 8),
                    _TodayCard(sub: current, l10n: l10n),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              stats.when(
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
                data: (s) => _StatsGrid(stats: s, l10n: l10n),
              ),
              const SizedBox(height: 24),
              Text(l10n.historyTitle, style: AppText.heading(size: 20)),
              const SizedBox(height: 12),
              history.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2)),
                ),
                error: (e, _) => Text(localizeApiError(l10n, e),
                    style: AppText.body(color: AppColors.muted, size: 13)),
                data: (list) => list.isEmpty
                    ? Container(
                        padding: const EdgeInsets.all(24),
                        decoration: cardDecoration(),
                        child: Center(
                          child: Column(
                            children: [
                              const Text('📜',
                                  style: TextStyle(fontSize: 32)),
                              const SizedBox(height: 8),
                              Text(l10n.historyEmpty,
                                  style: AppText.body(
                                      color: AppColors.muted, size: 14)),
                            ],
                          ),
                        ),
                      )
                    : Container(
                        decoration: cardDecoration(),
                        child: Column(
                          children: [
                            for (final (i, r) in list.indexed) ...[
                              if (i > 0) const Divider(height: 1),
                              _HistoryRow(redemption: r),
                            ],
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Big animated donut: coffeesLeft / total, 1.2 s easeOutBack fill.
class _DonutCounter extends StatelessWidget {
  const _DonutCounter({
    required this.left,
    required this.total,
    required this.l10n,
  });

  final int left;
  final int total;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : left / total;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: SizedBox(
          width: 220,
          height: 220,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: pct),
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeOutBack,
            builder: (context, t, _) => Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(220, 220),
                  painter: _DonutPainter(progress: t.clamp(0.0, 1.0)),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(left * (pct == 0 ? 1 : t / pct)).round().clamp(0, left)}',
                      style: AppText.heading(
                          size: 56, weight: FontWeight.w700),
                    ),
                    Text(
                      l10n.ofTotalLeft(total),
                      style: AppText.body(
                          color: AppColors.muted, size: 14),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.surface
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14,
    );
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..shader = const SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: 3 * math.pi / 2,
          colors: [AppColors.amber, AppColors.amberLight],
          transform: GradientRotation(-math.pi / 2),
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_DonutPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.sub, required this.l10n});

  final SubscriptionDto? sub;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final todayUsed = sub?.todayUsed ?? 0;
    final todayLimit = sub?.todayLimit ?? 2;
    final workday = sub?.workdayToday ?? true;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.todayOverline,
              style: AppText.overline(letterSpacing: 0.5)),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < todayLimit; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: Duration(milliseconds: 400 + i * 150),
                    curve: Curves.easeOutBack,
                    builder: (context, t, child) => Transform.scale(
                      scale: 0.8 + 0.2 * t.clamp(0.0, 1.0),
                      child: Opacity(
                          opacity: t.clamp(0.0, 1.0), child: child),
                    ),
                    child: _SlotTile(
                      used: i < todayUsed,
                      l10n: l10n,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              workday ? l10n.dailyLimitNote : l10n.notWorkday,
              textAlign: TextAlign.center,
              style: AppText.body(
                color: workday ? AppColors.borderStrong : AppColors.red,
                size: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SlotTile extends StatelessWidget {
  const _SlotTile({required this.used, required this.l10n});

  final bool used;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        gradient: used
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0x22D47C3A), Color(0x11D47C3A)],
              )
            : null,
        color: used ? null : AppColors.border,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          width: 2,
          color: used ? AppColors.amber : AppColors.borderStrong,
        ),
      ),
      child: Column(
        children: [
          Opacity(
            opacity: used ? 1 : 0.4,
            child: const Text('☕', style: TextStyle(fontSize: 28)),
          ),
          const SizedBox(height: 6),
          Text(
            used ? l10n.slotUsed : l10n.slotAvailable,
            style: AppText.body(
              size: 11,
              color: used ? AppColors.amber : AppColors.borderStrong,
              weight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats, required this.l10n});

  final StatsDto stats;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final items = [
      (l10n.statUsed, stats.coffeesUsed, '✅', AppColors.green),
      (l10n.statLeft, stats.coffeesLeft, '☕', AppColors.amber),
      (l10n.statDaysLeft, stats.daysLeft, '📅', AppColors.muted),
      (l10n.statCafesVisited, stats.cafesVisited, '📍', AppColors.red),
      (l10n.statStreak, stats.currentStreakDays, '🔥', AppColors.amberLight),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.55,
      children: items
          .map((item) => Container(
                padding: const EdgeInsets.all(14),
                decoration: cardDecoration(radius: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(item.$3, style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 4),
                    Text('${item.$2}',
                        style: AppText.heading(
                            size: 26,
                            color: item.$4,
                            weight: FontWeight.w700)),
                    Text(item.$1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                            color: AppColors.muted, size: 11)),
                  ],
                ),
              ))
          .toList(),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.redemption});

  final RedemptionDto redemption;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.coffee_rounded,
                size: 18, color: AppColors.amber),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(redemption.menuItemName ?? '—',
                    style:
                        AppText.body(size: 14, weight: FontWeight.w600)),
                if (redemption.cafeName != null)
                  Text(redemption.cafeName!,
                      style: AppText.body(
                          color: AppColors.muted, size: 12)),
              ],
            ),
          ),
          if (redemption.confirmedAt != null)
            Text(
              DateFormat.MMMd(locale)
                  .addPattern('· HH:mm')
                  .format(redemption.confirmedAt!.toLocal()),
              style:
                  AppText.body(color: AppColors.borderStrong, size: 11),
            ),
        ],
      ),
    );
  }
}
