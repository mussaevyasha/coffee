import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../theme.dart';
import 'api_client.dart';

/// Maps backend error codes to localized messages.
String localizeApiError(AppLocalizations l10n, Object error) {
  final e = ApiException.from(error);
  switch (e.code) {
    case 'OTP_INVALID':
    case 'INVALID_OTP':
    case 'OTP_WRONG_CODE':
      return l10n.errOtpInvalid;
    case 'OTP_EXPIRED':
      return l10n.errOtpExpired;
    case 'OTP_TOO_MANY_ATTEMPTS':
      return l10n.errOtpTooManyAttempts;
    case 'OTP_RESEND_COOLDOWN':
      return l10n.errOtpResendCooldown;
    case 'NO_SUBSCRIPTION':
      return l10n.errNoSubscription;
    case 'SUBSCRIPTION_EXPIRED':
      return l10n.errSubscriptionExpired;
    case 'DAILY_LIMIT_REACHED':
      return l10n.errDailyLimitReached;
    case 'NOT_A_WORKDAY':
      return l10n.errNotAWorkday;
    case 'NO_COFFEES_LEFT':
      return l10n.errNoCoffeesLeft;
    case 'QR_EXPIRED':
      return l10n.errQrExpired;
    case 'QR_ALREADY_USED':
      return l10n.errQrAlreadyUsed;
  }
  // Backend already localizes `message` via Accept-Language.
  if (e.message != null && e.message!.isNotEmpty) return e.message!;
  if (e.status == 401) return l10n.errUnauthorized;
  if (e.isNetwork) return l10n.errorNetwork;
  return l10n.errorGeneric;
}

void showErrorSnack(BuildContext context, Object error) {
  final l10n = AppLocalizations.of(context);
  showSnack(context, localizeApiError(l10n, error), isError: true);
}

void showSnack(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Row(
        children: [
          Icon(
            isError ? Icons.error_outline_rounded : Icons.check_circle_outline,
            color: isError ? AppColors.red : AppColors.green,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
    ));
}
