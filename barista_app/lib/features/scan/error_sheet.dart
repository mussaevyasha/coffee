import 'package:brewclub_barista/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/api_client.dart';
import '../../core/error_l10n.dart';
import '../../core/theme.dart';

/// Red bottom sheet for every backend scan error code (SPEC.md §1.4),
/// with a «Сканировать ещё» action. Resolves when dismissed.
Future<void> showScanErrorSheet(BuildContext context, ApiException error) {
  HapticFeedback.heavyImpact();
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: BaristaColors.bg,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: BaristaColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: BaristaColors.red.withValues(alpha: 0.12),
                  border: Border.all(
                    color: BaristaColors.red.withValues(alpha: 0.4),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.close_rounded,
                  color: BaristaColors.red,
                  size: 40,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                l10n.errorTitle,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(color: BaristaColors.red),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                localizedErrorMessage(l10n, error),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: BaristaColors.text,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: BaristaColors.red,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.qr_code_scanner, size: 20),
                label: Text(l10n.scanAgain),
              ),
            ],
          ),
        ),
      );
    },
  );
}
