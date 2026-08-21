import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/error_localizer.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/data/models.dart';
import '../../auth/providers/auth_providers.dart';

/// Bottom sheet: edit name, gender, city → PATCH /me.
class EditProfileSheet extends ConsumerStatefulWidget {
  const EditProfileSheet({super.key});

  @override
  ConsumerState<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<EditProfileSheet> {
  late final TextEditingController _nameController;
  String? _gender;
  CityDto? _city;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authControllerProvider).user;
    _nameController = TextEditingController(text: user?.name ?? '');
    _gender = user?.gender;
    _city = user?.city;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickCity() async {
    final cities = ref.read(citiesProvider).valueOrNull;
    final selected = await showModalBottomSheet<CityDto>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        if (cities == null) {
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child:
                    Text(l10n.regCityLabel, style: AppText.heading(size: 20)),
              ),
              for (final c in cities)
                ListTile(
                  title: Text(c.name, style: AppText.body(size: 15)),
                  trailing: c.id == _city?.id
                      ? const Icon(Icons.check_rounded,
                          color: AppColors.amber, size: 20)
                      : null,
                  onTap: () => Navigator.of(context).pop(c),
                ),
            ],
          ),
        );
      },
    );
    if (selected != null) setState(() => _city = selected);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final user = await ref.read(authApiProvider).patchMe(
            name: _nameController.text.trim(),
            gender: _gender,
            cityId: _city?.id,
          );
      ref.read(authControllerProvider.notifier).updateUser(user);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        showErrorSnack(context, e);
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Ensure cities are loading for the picker.
    ref.watch(citiesProvider);

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderStrong,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(l10n.editProfile, style: AppText.heading(size: 22)),
              const SizedBox(height: 20),
              Text(l10n.regNameLabel,
                  style: AppText.body(
                      color: AppColors.muted, size: 12, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                style: AppText.body(size: 15),
                decoration: InputDecoration(hintText: l10n.regNameHint),
              ),
              const SizedBox(height: 16),
              Text(l10n.regGenderLabel,
                  style: AppText.body(
                      color: AppColors.muted, size: 12, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: SelectChip(
                      label: '👨 ${l10n.genderMale}',
                      selected: _gender == 'MALE',
                      onTap: () => setState(() => _gender = 'MALE'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SelectChip(
                      label: '👩 ${l10n.genderFemale}',
                      selected: _gender == 'FEMALE',
                      onTap: () => setState(() => _gender = 'FEMALE'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(l10n.regCityLabel,
                  style: AppText.body(
                      color: AppColors.muted, size: 12, letterSpacing: 0.5)),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickCity,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 15),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: AppColors.borderStrong, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _city?.name ?? l10n.regCityHint,
                          style: AppText.body(
                            size: 15,
                            color: _city == null
                                ? AppColors.borderStrong
                                : AppColors.cream,
                          ),
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down_rounded,
                          color: AppColors.muted),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  label: l10n.actionSave,
                  loading: _saving,
                  onPressed:
                      _nameController.text.trim().isEmpty ? null : _save,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
