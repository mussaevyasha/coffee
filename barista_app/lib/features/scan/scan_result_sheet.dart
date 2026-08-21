import 'package:brewclub_barista/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/api_client.dart';
import '../../core/error_l10n.dart';
import '../../core/models.dart';
import '../../core/theme.dart';
import 'scan_providers.dart';

/// Shows the post-scan sheet: customer + allowance + drink picker + confirm.
/// Resolves with the [ConfirmResult] on success, or null if dismissed.
Future<ConfirmResult?> showScanResultSheet(
  BuildContext context,
  ScanResult result,
) {
  return showModalBottomSheet<ConfirmResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: BaristaColors.bg,
    builder: (_) => _ScanResultSheet(result: result),
  );
}

class _ScanResultSheet extends ConsumerStatefulWidget {
  const _ScanResultSheet({required this.result});

  final ScanResult result;

  @override
  ConsumerState<_ScanResultSheet> createState() => _ScanResultSheetState();
}

class _ScanResultSheetState extends ConsumerState<_ScanResultSheet> {
  String? _selectedId;
  bool _confirming = false;
  String? _error;

  static const _categoryOrder = ['COFFEE', 'TEA', 'OTHER'];

  Future<void> _confirm() async {
    final selected = _selectedId;
    if (selected == null || _confirming) return;
    setState(() {
      _confirming = true;
      _error = null;
    });
    try {
      final confirmed = await ref.read(scanRepositoryProvider).confirm(
            redemptionId: widget.result.redemptionId,
            menuItemId: selected,
          );
      if (!mounted) return;
      HapticFeedback.lightImpact();
      Navigator.of(context).pop(confirmed);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _confirming = false;
        _error = localizedErrorMessage(AppLocalizations.of(context), e);
      });
    }
  }

  String _categoryLabel(AppLocalizations l10n, String category) =>
      switch (category) {
        'COFFEE' => l10n.categoryCoffee,
        'TEA' => l10n.categoryTea,
        _ => l10n.categoryOther,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final result = widget.result;
    final allowance = result.allowance;

    final available =
        result.menu.where((m) => m.isAvailable).toList();
    final grouped = <String, List<MenuItem>>{};
    for (final item in available) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }
    final categories = [
      ..._categoryOrder.where(grouped.containsKey),
      ...grouped.keys.where((c) => !_categoryOrder.contains(c)),
    ];

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: BaristaColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              children: [
                // Customer + allowance.
                Row(
                  children: [
                    _Avatar(customer: result.customer),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            result.customer.name,
                            style:
                                Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              _Chip(
                                icon: Icons.today,
                                label: l10n.allowanceToday(
                                  allowance.todayUsed,
                                  allowance.todayLimit,
                                ),
                                color: BaristaColors.amber,
                              ),
                              _Chip(
                                icon: Icons.local_cafe_outlined,
                                label:
                                    l10n.coffeesLeft(allowance.coffeesLeft),
                                color: BaristaColors.green,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.chooseDrink.toUpperCase(),
                  style: overlineStyle(context),
                ),
                const SizedBox(height: 12),
                for (final category in categories) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8, top: 4),
                    child: Text(
                      _categoryLabel(l10n, category),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  ...grouped[category]!.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _DrinkTile(
                        item: item,
                        selected: item.id == _selectedId,
                        onTap: () =>
                            setState(() => _selectedId = item.id),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                if (_error != null)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: BaristaColors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: BaristaColors.red.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: BaristaColors.red),
                    ),
                  ),
              ],
            ),
          ),
          // Sticky confirm button.
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: BaristaColors.amber,
                  foregroundColor: BaristaColors.espresso,
                  minimumSize: const Size.fromHeight(56),
                  textStyle: GoogleFonts.inter(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onPressed:
                    _selectedId == null || _confirming ? null : _confirm,
                child: _confirming
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: BaristaColors.espresso,
                        ),
                      )
                    : Text(l10n.confirmButton),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.customer});

  final ScanCustomer customer;

  @override
  Widget build(BuildContext context) {
    final url = customer.avatarUrl;
    return Container(
      width: 62,
      height: 62,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: BaristaColors.surface,
        border: Border.all(color: BaristaColors.amber, width: 2),
        image: url != null && url.isNotEmpty
            ? DecorationImage(image: NetworkImage(url), fit: BoxFit.cover)
            : null,
      ),
      alignment: Alignment.center,
      child: url == null || url.isEmpty
          ? Text(
              customer.name.isNotEmpty
                  ? customer.name.characters.first.toUpperCase()
                  : '☕',
              style: GoogleFonts.playfairDisplay(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: BaristaColors.espresso,
              ),
            )
          : null,
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _DrinkTile extends StatelessWidget {
  const _DrinkTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final MenuItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: selected
            ? BaristaColors.amber.withValues(alpha: 0.12)
            : BaristaColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? BaristaColors.amber : BaristaColors.border,
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: selected
                      ? BaristaColors.amber
                      : BaristaColors.muted,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      if (item.volumeMl != null)
                        Text(
                          l10n.volumeMlValue(item.volumeMl!),
                          style: const TextStyle(
                            color: BaristaColors.muted,
                            fontSize: 12.5,
                          ),
                        ),
                    ],
                  ),
                ),
                if (item.extraCharge > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: BaristaColors.amber.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      l10n.extraChargeValue(item.extraCharge),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: BaristaColors.amber,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
