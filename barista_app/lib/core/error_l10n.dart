import 'package:brewclub_barista/l10n/app_localizations.dart';

import 'api_client.dart';

/// Maps a backend error code (SPEC.md §1.2/§1.4) to a localized message.
String localizedErrorMessage(AppLocalizations l10n, ApiException e) {
  switch (e.code) {
    case 'QR_EXPIRED':
      return l10n.errQrExpired;
    case 'QR_ALREADY_USED':
      return l10n.errQrAlreadyUsed;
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
    case 'QR_INVALID':
      return l10n.errQrInvalid;
    case 'NETWORK_ERROR':
      return l10n.errNetwork;
    default:
      return e.message ?? l10n.errUnknown;
  }
}
