import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/api/error_localizer.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../shell/main_shell.dart';
import '../data/models.dart';
import '../providers/auth_providers.dart';

/// NEW_USER registration step: name, gender, city (bottom sheet with
/// geolocation resolve) and language.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key, required this.registrationToken});

  final String registrationToken;

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameController = TextEditingController();
  String? _gender; // MALE | FEMALE
  CityDto? _city;
  late String _localeCode;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _localeCode = ref.read(localeControllerProvider).languageCode;
  }

  bool get _valid =>
      _nameController.text.trim().isNotEmpty && _gender != null && _city != null;

  Future<void> _pickCity() async {
    final selected = await showModalBottomSheet<CityDto>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _CityPickerSheet(),
    );
    if (selected != null) setState(() => _city = selected);
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      final session = await ref.read(authApiProvider).register(
            registrationToken: widget.registrationToken,
            name: _nameController.text.trim(),
            gender: _gender!,
            cityId: _city!.id,
            locale: _localeCode,
          );
      await ref
          .read(localeControllerProvider.notifier)
          .setLocale(_localeCode, syncBackend: false);
      await ref.read(authControllerProvider.notifier).completeLogin(session);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const MainShell()),
        (route) => false,
      );
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: AppText.body(
                color: AppColors.muted, size: 12, letterSpacing: 0.5)),
      );

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(leading: const BackButton(color: AppColors.muted)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          children: [
            Text(l10n.regTitle, style: AppText.heading(size: 28)),
            const SizedBox(height: 6),
            Text(l10n.regSubtitle,
                style: AppText.body(color: AppColors.muted, size: 14)),
            const SizedBox(height: 28),
            _label(l10n.regNameLabel),
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() {}),
              style: AppText.body(size: 15),
              decoration: InputDecoration(hintText: l10n.regNameHint),
            ),
            const SizedBox(height: 20),
            _label(l10n.regGenderLabel),
            Row(
              children: [
                Expanded(
                  child: _GenderButton(
                    label: '👨 ${l10n.genderMale}',
                    selected: _gender == 'MALE',
                    onTap: () => setState(() => _gender = 'MALE'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _GenderButton(
                    label: '👩 ${l10n.genderFemale}',
                    selected: _gender == 'FEMALE',
                    onTap: () => setState(() => _gender = 'FEMALE'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _label(l10n.regCityLabel),
            InkWell(
              onTap: _pickCity,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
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
            const SizedBox(height: 20),
            _label(l10n.regLanguageLabel),
            Row(
              children: [
                Expanded(
                  child: _GenderButton(
                    label: l10n.languageRussian,
                    selected: _localeCode == 'ru',
                    onTap: () => setState(() => _localeCode = 'ru'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _GenderButton(
                    label: l10n.languageKazakh,
                    selected: _localeCode == 'kk',
                    onTap: () => setState(() => _localeCode = 'kk'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              label: l10n.regSubmit,
              loading: _submitting,
              onPressed: _valid ? _submit : null,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _GenderButton extends StatelessWidget {
  const _GenderButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 13),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.amber : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.amber : AppColors.borderStrong,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: AppText.body(
            size: 14,
            color: selected ? AppColors.bg : AppColors.cream,
            weight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet: «📍 Определить автоматически» + city list from GET /cities.
class _CityPickerSheet extends ConsumerStatefulWidget {
  const _CityPickerSheet();

  @override
  ConsumerState<_CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends ConsumerState<_CityPickerSheet> {
  bool _resolving = false;

  Future<void> _resolveByLocation() async {
    setState(() => _resolving = true);
    final l10n = AppLocalizations.of(context);
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) showSnack(context, l10n.locationPermissionDenied, isError: true);
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.low),
      );
      final city = await ref
          .read(authApiProvider)
          .resolveCity(position.latitude, position.longitude);
      if (mounted) Navigator.of(context).pop(city);
    } catch (_) {
      if (mounted) showSnack(context, l10n.cityResolveFailed, isError: true);
    } finally {
      if (mounted) setState(() => _resolving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cities = ref.watch(citiesProvider);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              decoration: BoxDecoration(
                color: AppColors.borderStrong,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.regCityLabel, style: AppText.heading(size: 20)),
            ),
            ListTile(
              leading: _resolving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location_rounded,
                      color: AppColors.amber),
              title: Text(
                l10n.regCityAuto,
                style: AppText.body(
                    color: AppColors.amber,
                    size: 14,
                    weight: FontWeight.w600),
              ),
              onTap: _resolving ? null : _resolveByLocation,
            ),
            const Divider(height: 1),
            Flexible(
              child: cities.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(localizeApiError(l10n, e),
                          style:
                              AppText.body(color: AppColors.muted, size: 14)),
                      TextButton(
                        onPressed: () => ref.invalidate(citiesProvider),
                        child: Text(l10n.actionRetry,
                            style: AppText.body(color: AppColors.amber)),
                      ),
                    ],
                  ),
                ),
                data: (list) => ListView.separated(
                  shrinkWrap: true,
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) => ListTile(
                    title: Text(list[i].name, style: AppText.body(size: 15)),
                    onTap: () => Navigator.of(context).pop(list[i]),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
