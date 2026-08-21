import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/error_localizer.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/stars.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/providers/auth_providers.dart';
import '../data/models.dart';
import '../providers/cafes_providers.dart';
import 'cafe_detail_screen.dart';
import 'cafe_map_view.dart';

class CafesTab extends ConsumerStatefulWidget {
  const CafesTab({super.key});

  @override
  ConsumerState<CafesTab> createState() => _CafesTabState();
}

class _CafesTabState extends ConsumerState<CafesTab> {
  bool _mapView = false;
  String _filter = 'all';
  final _searchController = TextEditingController();
  String _search = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authControllerProvider).user;
    final query = (filter: _filter, search: _search);
    final cafes = ref.watch(cafesListProvider(query));

    final filters = [
      ('all', l10n.filterAll),
      ('open', l10n.filterOpen),
      ('top', l10n.filterTop),
      ('favorites', l10n.filterFavorites),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.cafesOverline,
                            style: AppText.overline(letterSpacing: 0.5)),
                        Text(
                          user?.city?.name ?? 'brewclub',
                          style: AppText.heading(size: 24),
                        ),
                      ],
                    ),
                  ),
                  // list/map toggle
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        _ToggleButton(
                          icon: Icons.view_list_rounded,
                          selected: !_mapView,
                          onTap: () => setState(() => _mapView = false),
                        ),
                        const SizedBox(width: 2),
                        _ToggleButton(
                          icon: Icons.map_rounded,
                          selected: _mapView,
                          onTap: () => setState(() => _mapView = true),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _search = v.trim()),
                style: AppText.body(size: 14),
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: AppColors.muted, size: 20),
                  suffixIcon: _search.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded,
                              color: AppColors.muted, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _search = '');
                          },
                        ),
                  isDense: true,
                ),
              ),
            ),
            SizedBox(
              height: 52,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
                scrollDirection: Axis.horizontal,
                itemCount: filters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) => SelectChip(
                  label: filters[i].$2,
                  selected: _filter == filters[i].$1,
                  onTap: () => setState(() => _filter = filters[i].$1),
                ),
              ),
            ),
            Expanded(
              child: cafes.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => _ErrorState(
                  message: localizeApiError(l10n, e),
                  onRetry: () => ref.invalidate(cafesListProvider(query)),
                ),
                data: (list) {
                  if (_mapView) {
                    return CafeMapView(cafes: list);
                  }
                  if (list.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('☕', style: TextStyle(fontSize: 48)),
                          const SizedBox(height: 12),
                          Text(l10n.emptyCafes,
                              style: AppText.body(
                                  color: AppColors.muted, size: 15)),
                        ],
                      ),
                    );
                  }
                  return RefreshIndicator(
                    color: AppColors.amber,
                    backgroundColor: AppColors.surface,
                    onRefresh: () async =>
                        ref.invalidate(cafesListProvider(query)),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
                      itemCount: list.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, i) => _CafeCard(
                        cafe: list[i],
                        index: i,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  const _ToggleButton({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.amber : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(icon,
            size: 18, color: selected ? AppColors.bg : AppColors.muted),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off_rounded,
              color: AppColors.borderStrong, size: 40),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: AppText.body(color: AppColors.muted, size: 14),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(l10n.actionRetry,
                style: AppText.body(
                    color: AppColors.amber, weight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _CafeCard extends StatelessWidget {
  const _CafeCard({required this.cafe, required this.index});

  final CafeDto cafe;
  final int index;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + 60 * (index.clamp(0, 5))),
      curve: Curves.easeOut,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child:
            Transform.translate(offset: Offset(0, 24 * (1 - t)), child: child),
      ),
      child: GestureDetector(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CafeDetailScreen(cafeId: cafe.id, cafe: cafe),
          ),
        ),
        child: Container(
          decoration: cardDecoration(),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 130,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: 'cafe-photo-${cafe.id}',
                      child: CafePhoto(url: cafe.photoUrl),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [Color(0xCC2D1A11), Colors.transparent],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: OpenChip(isOpen: cafe.isOpenNow),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(cafe.name,
                                  style: AppText.heading(size: 18)),
                              if (cafe.address != null) ...[
                                const SizedBox(height: 2),
                                Text(cafe.address!,
                                    style: AppText.body(
                                        color: AppColors.muted, size: 12)),
                              ],
                            ],
                          ),
                        ),
                        if (cafe.distanceKm != null)
                          Text(
                            l10n.distanceKm(
                                cafe.distanceKm!.toStringAsFixed(1)),
                            style: AppText.body(
                                color: AppColors.amber,
                                size: 12,
                                weight: FontWeight.w600),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        StarRating(rating: cafe.rating),
                        const SizedBox(width: 6),
                        Text(cafe.rating.toStringAsFixed(1),
                            style: AppText.body(
                                color: AppColors.amber,
                                size: 12,
                                weight: FontWeight.w600)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.reviewsCount(cafe.ratingCount),
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                                color: AppColors.borderStrong, size: 12),
                          ),
                        ),
                        if (cafe.todayHours != null)
                          Text('⏰ ${cafe.todayHours}',
                              style: AppText.body(
                                  color: AppColors.borderStrong, size: 12)),
                      ],
                    ),
                    if (cafe.tags.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: cafe.tags
                            .map((t) => Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.border,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(t,
                                      style: AppText.body(
                                          color: AppColors.muted, size: 11)),
                                ))
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cafe photo with graceful fallback.
class CafePhoto extends StatelessWidget {
  const CafePhoto({super.key, required this.url, this.fit = BoxFit.cover});

  final String? url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) return const _PhotoFallback();
    return Image.network(
      url!,
      fit: fit,
      errorBuilder: (_, _, _) => const _PhotoFallback(),
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : const _PhotoFallback(),
    );
  }
}

class _PhotoFallback extends StatelessWidget {
  const _PhotoFallback();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.border, AppColors.surfaceAlt],
        ),
      ),
      child: Center(child: Text('☕', style: TextStyle(fontSize: 40))),
    );
  }
}

class OpenChip extends StatelessWidget {
  const OpenChip({super.key, required this.isOpen});

  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: isOpen ? AppColors.green : AppColors.red,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isOpen ? l10n.open : l10n.closed,
        style: AppText.body(
            color: Colors.white, size: 11, weight: FontWeight.w600),
      ),
    );
  }
}
