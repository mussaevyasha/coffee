import 'package:brewclub_barista/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/api_client.dart';
import '../../core/error_l10n.dart';
import '../../core/models.dart';
import '../../core/storage.dart';
import '../../core/theme.dart';
import '../auth/auth_providers.dart';
import 'menu_edit_sheet.dart';
import 'menu_providers.dart';

/// Tab 3 «Меню»: cafe info, menu CRUD, language switcher, logout.
class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key});

  void _showError(BuildContext context, Object e) {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(localizedErrorMessage(l10n, toApiException(e))),
        backgroundColor: BaristaColors.red,
      ),
    );
  }

  Future<void> _toggleAvailability(
    BuildContext context,
    WidgetRef ref,
    MenuItem item,
    bool value,
  ) async {
    try {
      await ref
          .read(menuRepositoryProvider)
          .update(item.id, {'isAvailable': value});
    } on Object catch (e) {
      if (context.mounted) _showError(context, e);
    } finally {
      ref.invalidate(menuListProvider);
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    MenuItem item,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteConfirmTitle),
        content: Text(l10n.deleteConfirmBody(item.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelButton),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: BaristaColors.red),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.deleteButton),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(menuRepositoryProvider).delete(item.id);
    } on Object catch (e) {
      if (context.mounted) _showError(context, e);
    } finally {
      ref.invalidate(menuListProvider);
    }
  }

  Future<void> _changeLocale(WidgetRef ref, String code) async {
    ref.read(localeProvider.notifier).state = Locale(code);
    ref.read(apiClientProvider).localeCode = code;
    await ref.read(appStorageProvider).saveLocale(code);
    await ref.read(authControllerProvider.notifier).updateLocale(code);
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.logoutConfirmTitle),
        content: Text(l10n.logoutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelButton),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: BaristaColors.red),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.logoutButton),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }

  String _categoryLabel(AppLocalizations l10n, String category) =>
      switch (category) {
        'COFFEE' => l10n.categoryCoffee,
        'TEA' => l10n.categoryTea,
        _ => l10n.categoryOther,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final menu = ref.watch(menuListProvider);
    final locale = ref.watch(localeProvider).languageCode;
    final barista = auth.barista;
    final cafe = barista?.cafe;

    const categoryOrder = ['COFFEE', 'TEA', 'OTHER'];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.menuTitle)),
      body: RefreshIndicator(
        color: BaristaColors.amber,
        onRefresh: () => ref.refresh(menuListProvider.future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          children: [
            // Cafe info card.
            Text(l10n.cafeSection.toUpperCase(), style: overlineStyle(context)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: BaristaColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: BaristaColors.border, width: 1.5),
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: BaristaColors.amber.withValues(alpha: 0.15),
                    ),
                    child: const Icon(
                      Icons.storefront,
                      color: BaristaColors.amber,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cafe?.name ?? '—',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        if (cafe != null && cafe.address.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            cafe.address,
                            style: const TextStyle(
                              color: BaristaColors.muted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                        if (barista != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            barista.name,
                            style: const TextStyle(
                              color: BaristaColors.muted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Menu management.
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.menuSection.toUpperCase(),
                    style: overlineStyle(context),
                  ),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final changed = await showMenuItemSheet(context);
                    if (changed == true) ref.invalidate(menuListProvider);
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(l10n.addMenuItem),
                ),
              ],
            ),
            const SizedBox(height: 4),
            menu.when(
              skipLoadingOnRefresh: true,
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  children: [
                    Text(
                      localizedErrorMessage(l10n, toApiException(e)),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: BaristaColors.muted),
                    ),
                    TextButton.icon(
                      onPressed: () => ref.invalidate(menuListProvider),
                      icon: const Icon(Icons.refresh),
                      label: Text(l10n.retryButton),
                    ),
                  ],
                ),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Text(
                      l10n.menuEmpty,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: BaristaColors.muted),
                    ),
                  );
                }
                final grouped = <String, List<MenuItem>>{};
                for (final item in items) {
                  grouped.putIfAbsent(item.category, () => []).add(item);
                }
                final categories = [
                  ...categoryOrder.where(grouped.containsKey),
                  ...grouped.keys
                      .where((c) => !categoryOrder.contains(c)),
                ];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final category in categories) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 10, bottom: 8),
                        child: Text(
                          _categoryLabel(l10n, category),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      ...grouped[category]!.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _MenuItemTile(
                            item: item,
                            onToggle: (v) => _toggleAvailability(
                                context, ref, item, v),
                            onEdit: () async {
                              final changed =
                                  await showMenuItemSheet(context,
                                      item: item);
                              if (changed == true) {
                                ref.invalidate(menuListProvider);
                              }
                            },
                            onDelete: () => _delete(context, ref, item),
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 24),

            // Language.
            Text(l10n.languageLabel.toUpperCase(),
                style: overlineStyle(context)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: BaristaColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: BaristaColors.border, width: 1.5),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _LangButton(
                      label: l10n.languageRu,
                      selected: locale == 'ru',
                      onTap: () => _changeLocale(ref, 'ru'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _LangButton(
                      label: l10n.languageKk,
                      selected: locale == 'kk',
                      onTap: () => _changeLocale(ref, 'kk'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Logout.
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: BaristaColors.red,
                side: const BorderSide(
                    color: BaristaColors.red, width: 1.5),
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                textStyle: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: () => _logout(context, ref),
              icon: const Icon(Icons.logout, size: 20),
              label: Text(l10n.logoutButton),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItemTile extends StatelessWidget {
  const _MenuItemTile({
    required this.item,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final MenuItem item;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final details = <String>[
      if (item.volumeMl != null) l10n.volumeMlValue(item.volumeMl!),
      if (item.extraCharge > 0) l10n.extraChargeValue(item.extraCharge),
    ].join(' · ');
    return Container(
      decoration: BoxDecoration(
        color: BaristaColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BaristaColors.border, width: 1.5),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onEdit,
          onLongPress: onDelete,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: item.isAvailable
                              ? BaristaColors.text
                              : BaristaColors.muted,
                        ),
                      ),
                      if (details.isNotEmpty)
                        Text(
                          details,
                          style: const TextStyle(
                            color: BaristaColors.muted,
                            fontSize: 12.5,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: BaristaColors.muted, size: 21),
                  onPressed: onDelete,
                ),
                Switch(value: item.isAvailable, onChanged: onToggle),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LangButton extends StatelessWidget {
  const _LangButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? BaristaColors.espresso : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w600,
              color: selected ? BaristaColors.bg : BaristaColors.text,
            ),
          ),
        ),
      ),
    );
  }
}
