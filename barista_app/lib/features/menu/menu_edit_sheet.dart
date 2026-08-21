import 'package:brewclub_barista/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/api_client.dart';
import '../../core/error_l10n.dart';
import '../../core/models.dart';
import '../../core/theme.dart';
import 'menu_providers.dart';

/// Add (item == null) / edit bottom sheet for a menu position.
/// Resolves with true when the menu was changed.
Future<bool?> showMenuItemSheet(BuildContext context, {MenuItem? item}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: BaristaColors.bg,
    builder: (_) => Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: _MenuItemSheet(item: item),
    ),
  );
}

class _MenuItemSheet extends ConsumerStatefulWidget {
  const _MenuItemSheet({this.item});

  final MenuItem? item;

  @override
  ConsumerState<_MenuItemSheet> createState() => _MenuItemSheetState();
}

class _MenuItemSheetState extends ConsumerState<_MenuItemSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameRu;
  late final TextEditingController _nameKk;
  late final TextEditingController _volume;
  late final TextEditingController _extraCharge;
  late String _category;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _nameRu = TextEditingController(text: item?.nameRu ?? '');
    _nameKk = TextEditingController(text: item?.nameKk ?? '');
    _volume =
        TextEditingController(text: item?.volumeMl?.toString() ?? '');
    _extraCharge = TextEditingController(
      text: (item != null && item.extraCharge > 0)
          ? item.extraCharge.toString()
          : '',
    );
    _category = item?.category ?? 'COFFEE';
  }

  @override
  void dispose() {
    _nameRu.dispose();
    _nameKk.dispose();
    _volume.dispose();
    _extraCharge.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false) || _saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final repo = ref.read(menuRepositoryProvider);
    final volume = int.tryParse(_volume.text.trim());
    final extra = int.tryParse(_extraCharge.text.trim()) ?? 0;
    try {
      final existing = widget.item;
      if (existing == null) {
        await repo.create(
          nameRu: _nameRu.text.trim(),
          nameKk: _nameKk.text.trim(),
          category: _category,
          volumeMl: volume,
          extraCharge: extra,
        );
      } else {
        await repo.update(existing.id, {
          'nameRu': _nameRu.text.trim(),
          'nameKk': _nameKk.text.trim(),
          'category': _category,
          'volumeMl': volume,
          'extraCharge': extra,
        });
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = localizedErrorMessage(
          AppLocalizations.of(context),
          toApiException(e),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEdit = widget.item != null;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: BaristaColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                isEdit ? l10n.editMenuItem : l10n.addMenuItem,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _nameRu,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l10n.nameRuLabel),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l10n.fieldRequired
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameKk,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l10n.nameKkLabel),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l10n.fieldRequired
                    : null,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.categoryLabel.toUpperCase(),
                style: overlineStyle(context),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final entry in {
                    'COFFEE': l10n.categoryCoffee,
                    'TEA': l10n.categoryTea,
                    'OTHER': l10n.categoryOther,
                  }.entries) ...[
                    Expanded(
                      child: _CategoryChip(
                        label: entry.value,
                        selected: _category == entry.key,
                        onTap: () =>
                            setState(() => _category = entry.key),
                      ),
                    ),
                    if (entry.key != 'OTHER') const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _volume,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      decoration:
                          InputDecoration(labelText: l10n.volumeLabel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _extraCharge,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(5),
                      ],
                      decoration: InputDecoration(
                          labelText: l10n.extraChargeLabel),
                    ),
                  ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Container(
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
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: BaristaColors.amber,
                  foregroundColor: BaristaColors.espresso,
                  textStyle: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: BaristaColors.espresso,
                        ),
                      )
                    : Text(l10n.saveButton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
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
      color: selected ? BaristaColors.espresso : BaristaColors.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? BaristaColors.espresso
                  : BaristaColors.border,
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: selected ? BaristaColors.bg : BaristaColors.text,
            ),
          ),
        ),
      ),
    );
  }
}
