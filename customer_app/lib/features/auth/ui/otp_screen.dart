import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/error_localizer.dart';
import '../../../core/theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../shell/main_shell.dart';
import '../data/models.dart';
import '../providers/auth_providers.dart';
import 'register_screen.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({
    super.key,
    required this.phoneMasked,
    required this.phoneE164,
    this.resendAfterSeconds = 45,
    this.devCode,
  });

  final String phoneMasked;
  final String phoneE164;
  final int resendAfterSeconds;
  final String? devCode;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  // Hidden field holds the real value; 4 boxes render it.
  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  late int _secondsLeft;
  bool _verifying = false;
  bool _errored = false;

  @override
  void initState() {
    super.initState();
    _startTimer(widget.resendAfterSeconds);
    // devCode auto-fill in debug builds.
    if (kDebugMode && widget.devCode != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future<void>.delayed(const Duration(milliseconds: 600), () {
          if (mounted && _controller.text.isEmpty) {
            _controller.text = widget.devCode!;
            _onChanged(widget.devCode!);
          }
        });
      });
    }
  }

  void _startTimer(int seconds) {
    _timer?.cancel();
    setState(() => _secondsLeft = seconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  Future<void> _resend() async {
    try {
      final result =
          await ref.read(authApiProvider).requestOtp(widget.phoneE164);
      if (!mounted) return;
      _controller.clear();
      _startTimer(result.resendAfterSeconds);
      showSnack(context, AppLocalizations.of(context).otpSent);
      if (kDebugMode && result.devCode != null) {
        _controller.text = result.devCode!;
        _onChanged(result.devCode!);
      }
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    }
  }

  void _onChanged(String value) {
    setState(() => _errored = false);
    if (value.length == 4 && !_verifying) _verify(value);
  }

  Future<void> _verify(String code) async {
    setState(() => _verifying = true);
    try {
      final result =
          await ref.read(authApiProvider).verifyOtp(widget.phoneE164, code);
      if (!mounted) return;
      if (result.isNewUser) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => RegisterScreen(
              registrationToken: result.registrationToken!,
            ),
          ),
        );
      } else {
        HapticFeedback.lightImpact();
        await ref.read(authControllerProvider.notifier).completeLogin(
              AuthSession(
                accessToken: result.accessToken!,
                refreshToken: result.refreshToken!,
                user: result.user!,
              ),
            );
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const MainShell()),
          (route) => false,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errored = true;
        _controller.clear();
      });
      showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(leading: const BackButton(color: AppColors.muted)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('💬', style: TextStyle(fontSize: 28)),
              ),
              const SizedBox(height: 20),
              Text(l10n.otpTitle, style: AppText.heading(size: 28)),
              const SizedBox(height: 8),
              Text(
                l10n.otpSubtitle(widget.phoneMasked),
                style: AppText.body(color: AppColors.muted, size: 14),
              ),
              const SizedBox(height: 40),
              // 4 boxes over an invisible input.
              GestureDetector(
                onTap: () => _focus.requestFocus(),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Invisible real input.
                    SizedBox(
                      height: 1,
                      child: Opacity(
                        opacity: 0,
                        child: TextField(
                          controller: _controller,
                          focusNode: _focus,
                          autofocus: true,
                          keyboardType: TextInputType.number,
                          maxLength: 4,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          onChanged: _onChanged,
                        ),
                      ),
                    ),
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) {
                        final code = _controller.text;
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(4, (i) {
                            final filled = i < code.length;
                            final isCurrent = i == code.length;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 6),
                              width: 62,
                              height: 70,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  width: 2,
                                  color: _errored
                                      ? AppColors.red
                                      : filled || isCurrent
                                          ? AppColors.amber
                                          : AppColors.borderStrong,
                                ),
                              ),
                              child: Text(
                                filled ? code[i] : '',
                                style: AppText.heading(size: 28),
                              ),
                            );
                          }),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Center(
                child: _verifying
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      )
                    : _secondsLeft > 0
                        ? Text(
                            l10n.otpResendIn(_secondsLeft),
                            style: AppText.body(
                                color: AppColors.borderStrong, size: 13),
                          )
                        : TextButton(
                            onPressed: _resend,
                            child: Text(
                              l10n.otpResend,
                              style: AppText.body(
                                color: AppColors.amber,
                                size: 14,
                                weight: FontWeight.w600,
                              ),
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
