import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/api/error_localizer.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../shell/main_shell.dart';
import '../../subscription/data/models.dart';
import '../../subscription/providers/subscription_providers.dart';

class QrTab extends ConsumerStatefulWidget {
  const QrTab({super.key});

  @override
  ConsumerState<QrTab> createState() => _QrTabState();
}

class _QrTabState extends ConsumerState<QrTab>
    with TickerProviderStateMixin {
  QrTokenDto? _qr;
  Object? _error;
  Timer? _ticker;
  int _secondsLeft = 30;
  int _refreshEvery = 30;
  int? _lastTodayUsed;
  bool _celebrating = false;

  late final AnimationController _scanLine;
  late final AnimationController _swap; // fade/scale on refresh

  @override
  void initState() {
    super.initState();
    _scanLine = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _swap = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
      value: 1,
    );
    WakelockPlus.enable();
    _lastTodayUsed =
        ref.read(subscriptionProvider).valueOrNull?.todayUsed;
    _fetchQr(initial: true);
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    _ticker?.cancel();
    _scanLine.dispose();
    _swap.dispose();
    super.dispose();
  }

  bool get _hasActiveSub =>
      ref.read(subscriptionProvider).valueOrNull?.isActive ?? false;

  Future<void> _fetchQr({bool initial = false}) async {
    // Poll subscription state on every refresh cycle; celebrate when
    // todayUsed increases (barista confirmed a redemption).
    final sub = await ref
        .read(subscriptionProvider.notifier)
        .refreshSilently();
    if (!mounted) return;
    if (sub == null || !sub.isActive) {
      setState(() => _qr = null);
      _ticker?.cancel();
      return;
    }
    if (_lastTodayUsed != null && sub.todayUsed > _lastTodayUsed!) {
      _celebrate();
    }
    _lastTodayUsed = sub.todayUsed;

    try {
      if (!initial) await _swap.animateTo(0.4);
      final qr = await ref.read(subscriptionApiProvider).qrCurrent();
      if (!mounted) return;
      HapticFeedback.lightImpact();
      setState(() {
        _qr = qr;
        _error = null;
        _refreshEvery = qr.refreshInSeconds;
        _secondsLeft = qr.refreshInSeconds;
      });
      _swap.animateTo(1, curve: Curves.easeOutBack);
      _startTicker();
    } catch (e) {
      if (!mounted) return;
      _swap.animateTo(1);
      setState(() => _error = e);
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        t.cancel();
        _fetchQr();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _celebrate() {
    HapticFeedback.heavyImpact();
    setState(() => _celebrating = true);
    Future<void>.delayed(const Duration(milliseconds: 2400), () {
      if (mounted) setState(() => _celebrating = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sub = ref.watch(subscriptionProvider);

    // React to subscription becoming active (e.g. after checkout).
    ref.listen(subscriptionProvider, (prev, next) {
      final was = prev?.valueOrNull?.isActive ?? false;
      final now = next.valueOrNull?.isActive ?? false;
      if (!was && now && _qr == null) _fetchQr(initial: true);
    });

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.qrOverline,
                          style: AppText.overline(letterSpacing: 0.5)),
                      Text(l10n.qrTitle, style: AppText.heading(size: 24)),
                    ],
                  ),
                ),
                Expanded(
                  child: sub.isLoading && _qr == null
                      ? const Center(child: CircularProgressIndicator())
                      : _hasActiveSub
                          ? _buildQrBody(l10n)
                          : _LockedState(l10n: l10n),
                ),
              ],
            ),
            // Celebration overlay.
            IgnorePointer(
              child: AnimatedOpacity(
                opacity: _celebrating ? 1 : 0,
                duration: const Duration(milliseconds: 300),
                child: Container(
                  color: const Color(0xE61A0F0A),
                  alignment: Alignment.center,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.6, end: _celebrating ? 1 : 0.6),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutBack,
                    builder: (context, t, child) =>
                        Transform.scale(scale: t, child: child),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            color: AppColors.green.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.green, width: 2),
                          ),
                          child: const Icon(Icons.coffee_rounded,
                              size: 52, color: AppColors.green),
                        ),
                        const SizedBox(height: 20),
                        Text(l10n.coffeeRedeemed,
                            style: AppText.heading(size: 26)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQrBody(AppLocalizations l10n) {
    if (_error != null && _qr == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              localizeApiError(l10n, _error!),
              textAlign: TextAlign.center,
              style: AppText.body(color: AppColors.muted, size: 14),
            ),
            TextButton(
              onPressed: () => _fetchQr(initial: true),
              child: Text(l10n.actionRetry,
                  style: AppText.body(
                      color: AppColors.amber, weight: FontWeight.w600)),
            ),
          ],
        ),
      );
    }
    if (_qr == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return LayoutBuilder(builder: (context, constraints) {
      final cardWidth = math.min(320.0, constraints.maxWidth - 48);
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 110),
        child: Column(
          children: [
            // Cream QR card.
            ScaleTransition(
              scale: Tween(begin: 0.97, end: 1.0).animate(_swap),
              child: FadeTransition(
                opacity: _swap,
                child: Container(
                  width: cardWidth,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AppColors.cream,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: const [
                      BoxShadow(
                          color: Color(0x22D47C3A),
                          blurRadius: 80,
                          offset: Offset(0, 32)),
                      BoxShadow(
                          color: Color(0x80000000),
                          blurRadius: 32,
                          offset: Offset(0, 8)),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          RichText(
                            text: TextSpan(
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppColors.bg,
                              ),
                              children: const [
                                TextSpan(text: 'brew'),
                                TextSpan(
                                    text: 'club',
                                    style:
                                        TextStyle(color: AppColors.amber)),
                              ],
                            ),
                          ),
                          Text(
                            l10n.qrOneTime,
                            style: AppText.body(
                              color: AppColors.muted,
                              size: 10,
                              weight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Real QR + scan-line.
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              color: AppColors.bg,
                              padding: const EdgeInsets.all(14),
                              child: QrImageView(
                                data: _qr!.token,
                                version: QrVersions.auto,
                                size: cardWidth - 72,
                                backgroundColor: AppColors.bg,
                                eyeStyle: const QrEyeStyle(
                                  eyeShape: QrEyeShape.square,
                                  color: AppColors.amber,
                                ),
                                dataModuleStyle: const QrDataModuleStyle(
                                  dataModuleShape: QrDataModuleShape.square,
                                  color: AppColors.cream,
                                ),
                              ),
                            ),
                            // Animated scan line.
                            Positioned.fill(
                              child: AnimatedBuilder(
                                animation: _scanLine,
                                builder: (context, _) => Align(
                                  alignment: Alignment(
                                      0, -1 + 2 * _scanLine.value),
                                  child: Container(
                                    height: 2,
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 10),
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(colors: [
                                        Colors.transparent,
                                        AppColors.amber,
                                        Colors.transparent,
                                      ]),
                                      boxShadow: [
                                        BoxShadow(
                                            color: AppColors.amber,
                                            blurRadius: 8),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l10n.qrRefreshEvery,
                        style:
                            AppText.body(color: AppColors.muted, size: 11),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Countdown ring.
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(
                            begin: _secondsLeft / _refreshEvery,
                            end: _secondsLeft / _refreshEvery),
                        duration: const Duration(milliseconds: 300),
                        builder: (context, t, _) => CustomPaint(
                          size: const Size(56, 56),
                          painter: _RingPainter(progress: t),
                        ),
                      ),
                      Text('$_secondsLeft',
                          style: AppText.body(
                              size: 14, weight: FontWeight.w700)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.qrOneTimeCode,
                        style: AppText.body(
                            size: 13, weight: FontWeight.w600)),
                    Text(l10n.qrRefreshIn(_secondsLeft),
                        style: AppText.body(
                            color: AppColors.muted, size: 12)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: cardDecoration(radius: 16),
              child: Row(
                children: [
                  const Text('ℹ️', style: TextStyle(fontSize: 22)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.qrHint,
                      style: AppText.body(
                          color: AppColors.muted, size: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const radius = 22.0;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.surface
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..color = AppColors.amber
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _LockedState extends ConsumerWidget {
  const _LockedState({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(36),
                border: Border.all(color: AppColors.border, width: 1.5),
              ),
              child: const Icon(Icons.lock_outline_rounded,
                  size: 52, color: AppColors.borderStrong),
            ),
            const SizedBox(height: 24),
            Text(l10n.qrLockedTitle, style: AppText.heading(size: 24)),
            const SizedBox(height: 8),
            Text(
              l10n.qrLockedBody,
              textAlign: TextAlign.center,
              style: AppText.body(
                  color: AppColors.muted, size: 14, height: 1.5),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                label: l10n.qrLockedCta,
                onPressed: () =>
                    ref.read(currentTabProvider.notifier).state = 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
