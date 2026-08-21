import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'phone_screen.dart';

/// Hero landing: «Войти» / «Зарегистрироваться» — both lead to phone + OTP
/// (the backend NEW_USER flow decides whether registration data is needed).
class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  void _goPhone(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PhoneScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final height = MediaQuery.sizeOf(context).height;

    return Scaffold(
      body: Column(
        children: [
          // Hero image with gradient scrim.
          SizedBox(
            height: height * 0.45,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085'
                  '?w=800&h=600&fit=crop&auto=format',
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.surface, AppColors.bgDeep],
                      ),
                    ),
                    child: Center(
                      child: Text('☕', style: TextStyle(fontSize: 96)),
                    ),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x441A0F0A), AppColors.bg],
                    ),
                  ),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 16,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOut,
                    builder: (context, t, child) => Opacity(
                      opacity: t,
                      child: Transform.translate(
                        offset: Offset(0, 24 * (1 - t)),
                        child: child,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.authWelcomeTitle,
                            style: AppText.heading(size: 34)),
                        const SizedBox(height: 6),
                        Text(
                          l10n.authWelcomeSubtitle,
                          style:
                              AppText.body(color: AppColors.muted, size: 14),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOut,
              builder: (context, t, child) => Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(0, 40 * (1 - t)),
                  child: child,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 48),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PrimaryButton(
                      label: l10n.authRegister,
                      onPressed: () => _goPhone(context),
                    ),
                    const SizedBox(height: 14),
                    SecondaryButton(
                      label: l10n.authLogin,
                      onPressed: () => _goPhone(context),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.authTerms,
                      textAlign: TextAlign.center,
                      style: AppText.body(
                          color: AppColors.borderStrong, size: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
