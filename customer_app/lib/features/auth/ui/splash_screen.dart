import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/providers.dart';
import '../../../core/theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../shell/main_shell.dart';
import '../providers/auth_providers.dart';
import 'auth_screen.dart';
import 'onboarding_screen.dart';

/// Animated splash: steam + cup + ripples, logo fade-up at ~1.6 s, ≈2.6 s
/// total. Runs the auth bootstrap in parallel and routes when both finish.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _intro; // one-shot entrance
  late final AnimationController _loop; // steam & ripples
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..forward();
    _loop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();

    _start();
  }

  Future<void> _start() async {
    final bootstrap = ref.read(authControllerProvider.notifier).bootstrap();
    await Future.wait([
      bootstrap,
      Future<void>.delayed(const Duration(milliseconds: 2600)),
    ]);
    if (!mounted || _navigated) return;
    _navigated = true;

    final prefs = ref.read(appPrefsProvider);
    final auth = ref.read(authControllerProvider);

    Widget next;
    if (auth.status == AuthStatus.loggedIn) {
      next = const MainShell();
    } else if (!prefs.onboardingSeen) {
      next = const OnboardingScreen();
    } else {
      next = const AuthScreen();
    }
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, _, _) => next,
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _intro.dispose();
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.2),
            radius: 1.2,
            colors: [AppColors.bg, AppColors.bgDeep],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Cup entrance: scale + fade with easeOutBack.
              AnimatedBuilder(
                animation: Listenable.merge([_intro, _loop]),
                builder: (context, _) {
                  final enter = CurvedAnimation(
                    parent: _intro,
                    curve: const Interval(0.0, 0.35, curve: Curves.easeOutBack),
                  ).value;
                  return Opacity(
                    opacity: enter.clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: 0.7 + 0.3 * enter,
                      child: CustomPaint(
                        size: const Size(190, 200),
                        painter: _CupPainter(loopT: _loop.value),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 36),
              // Logo fade-up at ~1.6 s.
              AnimatedBuilder(
                animation: _intro,
                builder: (context, _) {
                  final t = CurvedAnimation(
                    parent: _intro,
                    curve: const Interval(0.6, 0.92, curve: Curves.easeOut),
                  ).value;
                  return Opacity(
                    opacity: t,
                    child: Transform.translate(
                      offset: Offset(0, 20 * (1 - t)),
                      child: Column(
                        children: [
                          RichText(
                            text: TextSpan(
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 38,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.5,
                                color: AppColors.cream,
                              ),
                              children: const [
                                TextSpan(text: 'brew'),
                                TextSpan(
                                  text: 'club',
                                  style: TextStyle(color: AppColors.amber),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.appTagline,
                            style: AppText.overline(letterSpacing: 3, size: 12),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CupPainter extends CustomPainter {
  _CupPainter({required this.loopT});

  /// 0..1 looping phase for steam & ripples.
  final double loopT;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cupTop = size.height * 0.42;
    final cupBottom = size.height * 0.82;

    _paintRipples(canvas, cx, cupBottom + 8);
    _paintCup(canvas, cx, cupTop, cupBottom);
    _paintSteam(canvas, cx, cupTop - 12);
  }

  void _paintCup(Canvas canvas, double cx, double top, double bottom) {
    final stroke = Paint()
      ..color = AppColors.amber
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    // Saucer.
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(cx, bottom + 6), width: 96, height: 16),
      Paint()..color = AppColors.border,
    );

    // Body (trapezoid).
    final body = Path()
      ..moveTo(cx - 33, top)
      ..lineTo(cx - 23, bottom)
      ..lineTo(cx + 23, bottom)
      ..lineTo(cx + 33, top)
      ..close();
    canvas.drawPath(body, Paint()..color = AppColors.surface);
    canvas.drawPath(body, stroke);

    // Handle.
    final handle = Path()
      ..moveTo(cx + 32, top + 12)
      ..cubicTo(cx + 54, top + 12, cx + 54, top + 38, cx + 30, top + 38);
    canvas.drawPath(handle, stroke..strokeWidth = 2.6);

    // Rim.
    final rimRect =
        Rect.fromCenter(center: Offset(cx, top), width: 66, height: 13);
    canvas.drawOval(rimRect, Paint()..color = AppColors.border);
    canvas.drawOval(rimRect, stroke..strokeWidth = 1.6);

    // Coffee surface + latte art.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, top), width: 54, height: 9),
      Paint()..color = AppColors.borderStrong,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, top), width: 28, height: 5),
      Paint()..color = const Color(0x807A4520),
    );
    final art = Path()
      ..moveTo(cx - 6, top - 0.5)
      ..quadraticBezierTo(cx, top - 3.5, cx + 6, top - 0.5);
    canvas.drawPath(
      art,
      Paint()
        ..color = AppColors.amber.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  void _paintSteam(Canvas canvas, double cx, double baseY) {
    // Three staggered trails rising & fading, with gentle sway.
    for (var i = 0; i < 3; i++) {
      final phase = (loopT + i * 0.33) % 1.0;
      final dx = cx + (i - 1) * 12.0;
      final rise = 40.0 * phase;
      final opacity = phase < 0.15
          ? phase / 0.15
          : (1 - phase).clamp(0.0, 1.0);
      final sway = math.sin((phase * 2 + i) * math.pi * 2) * 4;

      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            AppColors.amber.withValues(alpha: 0.55 * opacity),
            AppColors.amber.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(dx - 2, baseY - 58, 4, 58))
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final path = Path()..moveTo(dx, baseY - rise * 0.3);
      path.quadraticBezierTo(
        dx + sway,
        baseY - 14 - rise * 0.6,
        dx + sway * 0.4,
        baseY - 26 - rise,
      );
      canvas.drawPath(path, paint);
    }
  }

  void _paintRipples(Canvas canvas, double cx, double y) {
    for (var i = 0; i < 3; i++) {
      final phase = (loopT + i * 0.33) % 1.0;
      final opacity = (1 - phase) * 0.35;
      final w = 60.0 + 60.0 * phase;
      final h = 12.0 + 10.0 * phase;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, y), width: w, height: h),
        Paint()
          ..color = AppColors.amber.withValues(alpha: opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(_CupPainter oldDelegate) => oldDelegate.loopT != loopT;
}
