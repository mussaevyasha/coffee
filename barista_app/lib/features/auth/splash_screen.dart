import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';

/// Animated splash: cup + rising steam + wordmark fade-up (~2.5 s total).
/// Navigation is driven by the app shell reacting to auth state.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _steam;
  late final AnimationController _intro;

  @override
  void initState() {
    super.initState();
    _steam = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..forward();
  }

  @override
  void dispose() {
    _steam.dispose();
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cupIn = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOutBack),
    );
    final logoIn = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
    );
    return Scaffold(
      backgroundColor: BaristaColors.bg,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ScaleTransition(
              scale: cupIn,
              child: SizedBox(
                width: 140,
                height: 160,
                child: AnimatedBuilder(
                  animation: _steam,
                  builder: (context, _) => CustomPaint(
                    painter: _CupPainter(steamT: _steam.value),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            FadeTransition(
              opacity: logoIn,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.35),
                  end: Offset.zero,
                ).animate(logoIn),
                child: Column(
                  children: [
                    RichText(
                      text: TextSpan(
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          color: BaristaColors.espresso,
                        ),
                        children: const [
                          TextSpan(text: 'brew'),
                          TextSpan(
                            text: 'club',
                            style: TextStyle(color: BaristaColors.amber),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'STAFF',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        letterSpacing: 6,
                        fontWeight: FontWeight.w600,
                        color: BaristaColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CupPainter extends CustomPainter {
  _CupPainter({required this.steamT});

  final double steamT;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Saucer.
    final saucer = Paint()..color = BaristaColors.border;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.92),
        width: w * 0.9,
        height: h * 0.08,
      ),
      saucer,
    );

    // Cup body.
    final cup = Paint()..color = BaristaColors.espresso;
    final body = RRect.fromRectAndCorners(
      Rect.fromLTRB(w * 0.18, h * 0.42, w * 0.72, h * 0.88),
      bottomLeft: Radius.circular(w * 0.16),
      bottomRight: Radius.circular(w * 0.16),
      topLeft: const Radius.circular(4),
      topRight: const Radius.circular(4),
    );
    canvas.drawRRect(body, cup);

    // Handle.
    final handle = Paint()
      ..color = BaristaColors.espresso
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.06
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromLTRB(w * 0.66, h * 0.5, w * 0.9, h * 0.72),
      -1.2,
      2.4,
      false,
      handle,
    );

    // Coffee surface.
    final coffee = Paint()..color = BaristaColors.amber;
    canvas.drawOval(
      Rect.fromLTRB(w * 0.22, h * 0.40, w * 0.68, h * 0.47),
      coffee,
    );

    // Three staggered steam trails rising and fading.
    for (var i = 0; i < 3; i++) {
      final t = (steamT + i * 0.33) % 1.0;
      final x = w * (0.32 + i * 0.13);
      final rise = h * 0.26 * t;
      final opacity = (1 - t) * 0.55;
      final steam = Paint()
        ..color = BaristaColors.muted.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      final baseY = h * 0.34 - rise;
      final path = Path()
        ..moveTo(x, baseY + h * 0.10)
        ..cubicTo(
          x - w * 0.05, baseY + h * 0.06,
          x + w * 0.05, baseY + h * 0.03,
          x, baseY,
        );
      canvas.drawPath(path, steam);
    }
  }

  @override
  bool shouldRepaint(_CupPainter oldDelegate) =>
      oldDelegate.steamT != steamT;
}
