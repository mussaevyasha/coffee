import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/api/error_localizer.dart';
import '../../../core/providers.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/providers/auth_providers.dart';
import '../../subscription/providers/subscription_providers.dart';
import '../../subscription/ui/subscription_tab.dart';
import 'edit_profile_sheet.dart';

class ProfileTab extends ConsumerStatefulWidget {
  const ProfileTab({super.key});

  @override
  ConsumerState<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends ConsumerState<ProfileTab> {
  Future<void> _pickAvatar() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 85,
      );
      if (picked == null) return;
      // MVP: keep the avatar locally (upload endpoint is a TODO).
      await ref.read(appPrefsProvider).setAvatarPath(picked.path);
      if (mounted) setState(() {});
    } catch (_) {
      // Picker cancelled or unavailable — ignore.
    }
  }

  Future<void> _confirmLogout() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: l10n.logoutConfirmTitle,
      body: l10n.logoutConfirmBody,
      action: l10n.logout,
    );
    if (confirmed != true || !mounted) return;
    await ref.read(authControllerProvider.notifier).logout();
    // Navigation handled by the auth listener in app.dart.
  }

  Future<void> _confirmDelete() async {
    final l10n = AppLocalizations.of(context);
    final first = await _confirm(
      title: l10n.deleteConfirmTitle,
      body: l10n.deleteConfirmBody,
      action: l10n.actionDelete,
      danger: true,
    );
    if (first != true || !mounted) return;
    final second = await _confirm(
      title: l10n.deleteConfirmFinalTitle,
      body: l10n.deleteConfirmFinalBody,
      action: l10n.actionDelete,
      danger: true,
    );
    if (second != true || !mounted) return;
    try {
      await ref.read(authControllerProvider.notifier).deleteAccount();
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    }
  }

  Future<bool?> _confirm({
    required String title,
    required String body,
    required String action,
    bool danger = false,
  }) {
    final l10n = AppLocalizations.of(context);
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel,
                style: AppText.body(color: AppColors.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              action,
              style: AppText.body(
                color: danger ? AppColors.red : AppColors.amber,
                weight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openEditSheet() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const EditProfileSheet(),
    );
    if (saved == true && mounted) {
      showSnack(context, AppLocalizations.of(context).profileSaved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authControllerProvider).user;
    final locale = ref.watch(localeControllerProvider).languageCode;
    final sub = ref.watch(subscriptionProvider).valueOrNull;
    final avatarPath = ref.read(appPrefsProvider).avatarPath;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
          children: [
            Text(l10n.profileOverline,
                style: AppText.overline(letterSpacing: 0.5)),
            Text(l10n.tabProfile, style: AppText.heading(size: 24)),
            const SizedBox(height: 20),
            // Header: avatar + name + phone + city.
            Row(
              children: [
                GestureDetector(
                  onTap: _pickAvatar,
                  child: Stack(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(22),
                          border:
                              Border.all(color: AppColors.amber, width: 2),
                        ),
                        child: avatarPath != null &&
                                File(avatarPath).existsSync()
                            ? Image.file(File(avatarPath), fit: BoxFit.cover)
                            : const Center(
                                child: Icon(Icons.person_rounded,
                                    size: 36, color: AppColors.muted)),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: AppColors.amber,
                            borderRadius: BorderRadius.circular(8),
                            border:
                                Border.all(color: AppColors.bg, width: 2),
                          ),
                          child: const Icon(Icons.edit_rounded,
                              size: 13, color: AppColors.bg),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.name ?? '',
                          style: AppText.heading(size: 22)),
                      const SizedBox(height: 2),
                      Text(user?.phone ?? '',
                          style: AppText.body(
                              color: AppColors.muted, size: 13)),
                      if (user?.city != null) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: AppColors.border, width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.location_city_rounded,
                                  size: 12, color: AppColors.muted),
                              const SizedBox(width: 4),
                              Text(user!.city!.name,
                                  style: AppText.body(
                                      color: AppColors.muted, size: 11)),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Plan info.
            if (sub != null)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(18),
                decoration: cardDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.surface, AppColors.border],
                  ),
                  borderColor: const Color(0x44D47C3A),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.subActive,
                              style: AppText.overline(
                                  size: 11, letterSpacing: 0.5)),
                          const SizedBox(height: 4),
                          Text(sub.plan.name,
                              style: AppText.heading(size: 20)),
                          Text(
                            l10n.coffeesPerMonth(sub.plan.coffeesPerMonth),
                            style: AppText.body(
                                color: AppColors.muted, size: 12),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${formatPrice(context, sub.plan.priceKzt)} ₸',
                      style:
                          AppText.heading(size: 20, color: AppColors.amber),
                    ),
                  ],
                ),
              ),
            // Settings group.
            _Group(children: [
              _Row(
                icon: Icons.person_outline_rounded,
                label: l10n.editProfile,
                sub: l10n.editProfileSub,
                onTap: _openEditSheet,
              ),
            ]),
            const SizedBox(height: 16),
            // Language switcher.
            Container(
              decoration: cardDecoration(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.language_rounded,
                          size: 20, color: AppColors.muted),
                      const SizedBox(width: 10),
                      Text(l10n.language,
                          style: AppText.body(
                              size: 14, weight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SelectChip(
                          label: l10n.languageRussian,
                          selected: locale == 'ru',
                          onTap: () => ref
                              .read(localeControllerProvider.notifier)
                              .setLocale('ru'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SelectChip(
                          label: l10n.languageKazakh,
                          selected: locale == 'kk',
                          onTap: () => ref
                              .read(localeControllerProvider.notifier)
                              .setLocale('kk'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _Group(children: [
              _Row(
                icon: Icons.description_outlined,
                label: l10n.termsOfUse,
                onTap: () {},
              ),
              _Row(
                icon: Icons.shield_outlined,
                label: l10n.privacyPolicy,
                onTap: () {},
              ),
              _Row(
                icon: Icons.support_agent_rounded,
                label: l10n.support,
                onTap: () {},
              ),
            ]),
            const SizedBox(height: 16),
            _Group(children: [
              _Row(
                icon: Icons.logout_rounded,
                label: l10n.logout,
                onTap: _confirmLogout,
              ),
              _Row(
                icon: Icons.delete_outline_rounded,
                label: l10n.deleteAccount,
                labelColor: AppColors.red,
                iconColor: AppColors.red,
                onTap: _confirmDelete,
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: cardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) const Divider(height: 1),
            child,
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    this.sub,
    this.onTap,
    this.labelColor = AppColors.cream,
    this.iconColor = AppColors.muted,
  });

  final IconData icon;
  final String label;
  final String? sub;
  final VoidCallback? onTap;
  final Color labelColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: AppText.body(
                          size: 14,
                          color: labelColor,
                          weight: FontWeight.w500)),
                  if (sub != null)
                    Text(sub!,
                        style: AppText.body(
                            color: AppColors.muted, size: 12)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                size: 20, color: AppColors.borderStrong),
          ],
        ),
      ),
    );
  }
}
