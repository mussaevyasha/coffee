import 'package:brewclub_barista/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/api_client.dart';
import '../../core/models.dart';
import '../../core/theme.dart';
import 'error_sheet.dart';
import 'scan_providers.dart';
import 'scan_result_sheet.dart';
import 'success_screen.dart';

/// Full-screen QR scanner with amber corner-bracket overlay, animated scan
/// line and torch toggle. SPEC.md §4 item 2.
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen>
    with SingleTickerProviderStateMixin {
  final MobileScannerController _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );
  late final AnimationController _scanLine;

  bool _processing = false;
  bool _torchOn = false;
  String? _lastCode;
  DateTime _lastDetectedAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    _scanLine = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scanLine.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_processing || !mounted) return;
    final raw = capture.barcodes
        .map((b) => b.rawValue)
        .whereType<String>()
        .where((v) => v.isNotEmpty)
        .firstOrNull;
    if (raw == null) return;

    // Debounce duplicate detections of the same code (customer QR rotates
    // every 30 s; the camera fires continuously).
    final now = DateTime.now();
    if (raw == _lastCode &&
        now.difference(_lastDetectedAt) < const Duration(seconds: 3)) {
      _lastDetectedAt = now;
      return;
    }
    _lastCode = raw;
    _lastDetectedAt = now;

    setState(() => _processing = true);
    HapticFeedback.lightImpact();

    final repo = ref.read(scanRepositoryProvider);
    try {
      final result = await repo.scan(raw);
      if (!mounted) return;
      await _showResultFlow(result);
    } on ApiException catch (e) {
      if (!mounted) return;
      await showScanErrorSheet(context, e);
    } finally {
      // Allow re-scan of the same value after an error only after debounce.
      if (mounted) setState(() => _processing = false);
    }
  }

  Future<void> _showResultFlow(ScanResult result) async {
    final repo = ref.read(scanRepositoryProvider);
    final confirmed = await showScanResultSheet(context, result);
    if (!mounted) return;
    if (confirmed == null) {
      // Barista dismissed: release the PENDING redemption.
      await repo.cancel(result.redemptionId);
      return;
    }
    HapticFeedback.lightImpact();
    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (_, animation, _) => FadeTransition(
          opacity: animation,
          child: SuccessScreen(result: confirmed),
        ),
      ),
    );
  }

  Future<void> _toggleTorch() async {
    await _controller.toggleTorch();
    if (mounted) setState(() => _torchOn = !_torchOn);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = MediaQuery.sizeOf(context);
    final window = size.width * 0.68;
    final windowRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.42),
      width: window,
      height: window,
    );
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          // Dim everything outside the scan window + amber corner brackets.
          AnimatedBuilder(
            animation: _scanLine,
            builder: (context, _) => CustomPaint(
              painter: _ScannerOverlayPainter(
                window: windowRect,
                scanLineT: _scanLine.value,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _RoundIconButton(
                        icon: Icons.close,
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                      _RoundIconButton(
                        icon: _torchOn ? Icons.flash_on : Icons.flash_off,
                        active: _torchOn,
                        onTap: _toggleTorch,
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(bottom: 64),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: _processing
                        ? Column(
                            key: const ValueKey('processing'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(
                                width: 28,
                                height: 28,
                                child: CircularProgressIndicator(
                                  color: BaristaColors.amber,
                                  strokeWidth: 3,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                l10n.scanProcessing,
                                style: const TextStyle(color: Colors.white),
                              ),
                            ],
                          )
                        : Container(
                            key: const ValueKey('hint'),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              l10n.scanHint,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active
          ? BaristaColors.amber
          : Colors.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 46,
          height: 46,
          child: Icon(
            icon,
            color: active ? BaristaColors.espresso : Colors.white,
            size: 22,
          ),
        ),
      ),
    );
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  _ScannerOverlayPainter({required this.window, required this.scanLineT});

  final Rect window;
  final double scanLineT;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = 24.0;
    final windowRRect =
        RRect.fromRectAndRadius(window, const Radius.circular(radius));

    // Dim outside the window.
    final overlay = Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      Path()..addRRect(windowRRect),
    );
    canvas.drawPath(
      overlay,
      Paint()..color = Colors.black.withValues(alpha: 0.55),
    );

    // Amber corner brackets.
    final bracket = Paint()
      ..color = BaristaColors.amber
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    const len = 34.0;
    final l = window.left;
    final t = window.top;
    final r = window.right;
    final b = window.bottom;

    void corner(Offset start, Offset mid1, Offset mid2, Offset end) {
      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..lineTo(mid1.dx, mid1.dy)
        ..arcToPoint(mid2, radius: const Radius.circular(radius))
        ..lineTo(end.dx, end.dy);
      canvas.drawPath(path, bracket);
    }

    // Top-left / top-right / bottom-right / bottom-left.
    corner(Offset(l, t + len), Offset(l, t + radius), Offset(l + radius, t),
        Offset(l + len, t));
    corner(Offset(r - len, t), Offset(r - radius, t), Offset(r, t + radius),
        Offset(r, t + len));
    corner(Offset(r, b - len), Offset(r, b - radius), Offset(r - radius, b),
        Offset(r - len, b));
    corner(Offset(l + len, b), Offset(l + radius, b), Offset(l, b - radius),
        Offset(l, b - len));

    // Animated horizontal scan line sweeping inside the window.
    final y = window.top + 12 + (window.height - 24) * scanLineT;
    final line = Paint()
      ..shader = LinearGradient(
        colors: [
          BaristaColors.amber.withValues(alpha: 0),
          BaristaColors.amber,
          BaristaColors.amber.withValues(alpha: 0),
        ],
      ).createShader(
        Rect.fromLTWH(window.left + 16, y - 1, window.width - 32, 2),
      )
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(window.left + 16, y),
      Offset(window.right - 16, y),
      line,
    );
  }

  @override
  bool shouldRepaint(_ScannerOverlayPainter oldDelegate) =>
      oldDelegate.scanLineT != scanLineT || oldDelegate.window != window;
}
