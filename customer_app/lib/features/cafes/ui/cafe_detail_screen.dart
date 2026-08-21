import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/api/error_localizer.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/stars.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/models.dart';
import '../providers/cafes_providers.dart';
import 'cafes_tab.dart';

class CafeDetailScreen extends ConsumerStatefulWidget {
  const CafeDetailScreen({super.key, required this.cafeId, this.cafe});

  final String cafeId;

  /// Optional list card data for instant header while detail loads.
  final CafeDto? cafe;

  @override
  ConsumerState<CafeDetailScreen> createState() => _CafeDetailScreenState();
}

class _CafeDetailScreenState extends ConsumerState<CafeDetailScreen> {
  bool? _favoriteOverride;

  Future<void> _toggleFavorite(CafeDto cafe) async {
    final next = !(_favoriteOverride ?? cafe.isFavorite);
    setState(() => _favoriteOverride = next);
    HapticFeedback.lightImpact();
    try {
      await ref.read(cafesApiProvider).setFavorite(widget.cafeId, next);
      ref.invalidate(cafeDetailProvider(widget.cafeId));
    } catch (e) {
      if (mounted) {
        setState(() => _favoriteOverride = !next);
        showErrorSnack(context, e);
      }
    }
  }

  Future<void> _openReviewSheet() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ReviewSheet(cafeId: widget.cafeId),
    );
    if (saved == true && mounted) {
      showSnack(context, AppLocalizations.of(context).reviewSaved);
      ref.invalidate(cafeReviewsProvider(widget.cafeId));
      ref.invalidate(cafeDetailProvider(widget.cafeId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final detail = ref.watch(cafeDetailProvider(widget.cafeId));
    final reviews = ref.watch(cafeReviewsProvider(widget.cafeId));

    final cafe = detail.valueOrNull?.cafe ?? widget.cafe;
    final isFavorite = _favoriteOverride ?? cafe?.isFavorite ?? false;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 230,
            pinned: true,
            backgroundColor: AppColors.bg,
            leading: _RoundIconButton(
              icon: Icons.arrow_back_rounded,
              onTap: () => Navigator.of(context).pop(),
            ),
            actions: [
              _RoundIconButton(
                icon: isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_outline_rounded,
                color: isFavorite ? AppColors.red : AppColors.cream,
                onTap: cafe == null ? null : () => _toggleFavorite(cafe),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'cafe-photo-${widget.cafeId}',
                    child: CafePhoto(url: cafe?.photoUrl),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, AppColors.bg],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (cafe != null) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                            child:
                                Text(cafe.name, style: AppText.heading(size: 26))),
                        OpenChip(isOpen: cafe.isOpenNow),
                      ],
                    ),
                    if (cafe.address != null) ...[
                      const SizedBox(height: 4),
                      Text(cafe.address!,
                          style:
                              AppText.body(color: AppColors.muted, size: 13)),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        StarRating(rating: cafe.rating, size: 14),
                        const SizedBox(width: 6),
                        Text(cafe.rating.toStringAsFixed(1),
                            style: AppText.body(
                                color: AppColors.amber,
                                size: 13,
                                weight: FontWeight.w600)),
                        const SizedBox(width: 8),
                        Text(l10n.reviewsCount(cafe.ratingCount),
                            style: AppText.body(
                                color: AppColors.borderStrong, size: 12)),
                      ],
                    ),
                    if (cafe.description != null &&
                        cafe.description!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(cafe.description!,
                          style: AppText.body(
                              color: AppColors.muted, size: 14, height: 1.5)),
                    ],
                    if (cafe.tags.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: cafe.tags
                            .map((t) => Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                        color: AppColors.border, width: 1),
                                  ),
                                  child: Text(t,
                                      style: AppText.body(
                                          color: AppColors.muted, size: 11)),
                                ))
                            .toList(),
                      ),
                    ],
                  ],
                  const SizedBox(height: 24),
                  detail.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (e, _) => Center(
                      child: Column(
                        children: [
                          Text(localizeApiError(l10n, e),
                              style: AppText.body(
                                  color: AppColors.muted, size: 14)),
                          TextButton(
                            onPressed: () => ref.invalidate(
                                cafeDetailProvider(widget.cafeId)),
                            child: Text(l10n.actionRetry,
                                style:
                                    AppText.body(color: AppColors.amber)),
                          ),
                        ],
                      ),
                    ),
                    data: (d) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (d.hours.isNotEmpty) ...[
                          _SectionTitle(l10n.cafeHours),
                          Container(
                            decoration: cardDecoration(),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            child: Column(
                              children: d.hours
                                  .map((h) => _HourRow(hour: h))
                                  .toList(),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                        _SectionTitle(l10n.cafeMenu),
                        if (d.menu.isEmpty)
                          Text(l10n.menuEmpty,
                              style: AppText.body(
                                  color: AppColors.muted, size: 14))
                        else
                          _MenuSection(menu: d.menu),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                  _SectionTitle(l10n.cafeReviews),
                  reviews.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2)),
                    ),
                    error: (e, _) => Text(localizeApiError(l10n, e),
                        style:
                            AppText.body(color: AppColors.muted, size: 13)),
                    data: (list) => list.isEmpty
                        ? Text(l10n.noReviews,
                            style: AppText.body(
                                color: AppColors.muted, size: 14))
                        : Column(
                            children: list
                                .map((r) => _ReviewCard(review: r))
                                .toList(),
                          ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: SecondaryButton(
                      label: l10n.leaveReview,
                      icon: Icons.rate_review_outlined,
                      onPressed: _openReviewSheet,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    this.onTap,
    this.color = AppColors.cream,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: const BoxDecoration(
            color: Color(0xAA1A0F0A),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 20, color: color),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(text, style: AppText.heading(size: 20)),
    );
  }
}

class _HourRow extends StatelessWidget {
  const _HourRow({required this.hour});

  final CafeHourDto hour;

  String _dayName(AppLocalizations l10n, int day) => switch (day) {
        1 => l10n.day1,
        2 => l10n.day2,
        3 => l10n.day3,
        4 => l10n.day4,
        5 => l10n.day5,
        6 => l10n.day6,
        _ => l10n.day7,
      };

  String _fmt(String? t) {
    if (t == null) return '—';
    final parts = t.split(':');
    return parts.length >= 2 ? '${parts[0]}:${parts[1]}' : t;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = DateTime.now().weekday == hour.dayOfWeek;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _dayName(l10n, hour.dayOfWeek),
              style: AppText.body(
                size: 13,
                color: today ? AppColors.cream : AppColors.muted,
                weight: today ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          Text(
            hour.isClosed
                ? l10n.dayClosed
                : '${_fmt(hour.opensAt)}–${_fmt(hour.closesAt)}',
            style: AppText.body(
              size: 13,
              color: hour.isClosed
                  ? AppColors.red
                  : today
                      ? AppColors.amber
                      : AppColors.muted,
              weight: today ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.menu});

  final List<MenuItemDto> menu;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = ['COFFEE', 'TEA', 'OTHER'];
    final labels = {
      'COFFEE': l10n.categoryCoffee,
      'TEA': l10n.categoryTea,
      'OTHER': l10n.categoryOther,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final cat in categories)
          if (menu.any((m) => m.category == cat)) ...[
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 8),
              child: Text(
                labels[cat]!.toUpperCase(),
                style: AppText.overline(size: 11, letterSpacing: 1),
              ),
            ),
            Container(
              decoration: cardDecoration(),
              margin: const EdgeInsets.only(bottom: 12),
              child: Column(
                children: [
                  for (final (i, item)
                      in menu.where((m) => m.category == cat).indexed) ...[
                    if (i > 0) const Divider(height: 1),
                    _MenuRow(item: item),
                  ],
                ],
              ),
            ),
          ],
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.item});

  final MenuItemDto item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dim = !item.isAvailable;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(Icons.coffee_outlined,
              size: 18,
              color: dim ? AppColors.borderStrong : AppColors.amber),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              item.name,
              style: AppText.body(
                size: 14,
                color: dim ? AppColors.borderStrong : AppColors.cream,
                weight: FontWeight.w500,
              ),
            ),
          ),
          if (item.volumeMl != null)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(l10n.volumeMl(item.volumeMl!),
                  style: AppText.body(
                      color: AppColors.borderStrong, size: 12)),
            ),
          if (item.extraCharge > 0)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(
                l10n.extraCharge(item.extraCharge),
                style: AppText.body(
                    color: AppColors.amber,
                    size: 13,
                    weight: FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final ReviewDto review;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: cardDecoration(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(review.userName,
                    style: AppText.body(
                        size: 14, weight: FontWeight.w600)),
              ),
              StarRating(rating: review.rating.toDouble()),
            ],
          ),
          if (review.text != null && review.text!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(review.text!,
                style: AppText.body(
                    color: AppColors.muted, size: 13, height: 1.45)),
          ],
          if (review.createdAt != null) ...[
            const SizedBox(height: 6),
            Text(
              DateFormat.yMMMd(locale).format(review.createdAt!),
              style:
                  AppText.body(color: AppColors.borderStrong, size: 11),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReviewSheet extends ConsumerStatefulWidget {
  const _ReviewSheet({required this.cafeId});

  final String cafeId;

  @override
  ConsumerState<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends ConsumerState<_ReviewSheet> {
  int _rating = 5;
  final _textController = TextEditingController();
  bool _sending = false;

  Future<void> _submit() async {
    setState(() => _sending = true);
    try {
      await ref
          .read(cafesApiProvider)
          .postReview(widget.cafeId, _rating, _textController.text.trim());
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        showErrorSnack(context, e);
        setState(() => _sending = false);
      }
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
              Text(l10n.yourReview, style: AppText.heading(size: 22)),
              const SizedBox(height: 16),
              Center(
                child: StarInput(
                  value: _rating,
                  onChanged: (v) => setState(() => _rating = v),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _textController,
                maxLines: 4,
                style: AppText.body(size: 14),
                decoration: InputDecoration(hintText: l10n.reviewHint),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  label: l10n.reviewSend,
                  loading: _sending,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
