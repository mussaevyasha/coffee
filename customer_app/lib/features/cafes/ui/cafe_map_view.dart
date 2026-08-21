import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme.dart';
import '../../../core/widgets/stars.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/models.dart';
import '../providers/cafes_providers.dart';
import 'cafe_detail_screen.dart';
import 'cafes_tab.dart';

/// flutter_map + OSM tiles: amber markers for open cafes, dim for closed,
/// user location dot, tap marker → bottom sheet card.
class CafeMapView extends ConsumerWidget {
  const CafeMapView({super.key, required this.cafes});

  final List<CafeDto> cafes;

  static const _almaty = LatLng(43.238949, 76.889709);

  void _showCafeSheet(BuildContext context, CafeDto cafe) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => _CafeSheet(cafe: cafe),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final position = ref.watch(userPositionProvider).valueOrNull;
    final withCoords =
        cafes.where((c) => c.lat != null && c.lon != null).toList();

    final center = withCoords.isNotEmpty
        ? LatLng(withCoords.first.lat!, withCoords.first.lon!)
        : position != null
            ? LatLng(position.latitude, position.longitude)
            : _almaty;

    return FlutterMap(
      options: MapOptions(
        initialCenter: center,
        initialZoom: 13,
        backgroundColor: AppColors.surfaceAlt,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'kz.brewclub.brewclub',
        ),
        MarkerLayer(
          markers: [
            if (position != null)
              Marker(
                point: LatLng(position.latitude, position.longitude),
                width: 22,
                height: 22,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.amber,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.cream, width: 3),
                    boxShadow: const [
                      BoxShadow(color: Color(0x44D47C3A), blurRadius: 8),
                    ],
                  ),
                ),
              ),
            ...withCoords.map(
              (cafe) => Marker(
                point: LatLng(cafe.lat!, cafe.lon!),
                width: 46,
                height: 46,
                child: GestureDetector(
                  onTap: () => _showCafeSheet(context, cafe),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: cafe.isOpenNow
                              ? AppColors.amber
                              : AppColors.borderStrong,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppColors.bgDeep, width: 1.5),
                          boxShadow: const [
                            BoxShadow(
                                color: Color(0x60000000), blurRadius: 8),
                          ],
                        ),
                        child: Icon(
                          Icons.coffee_rounded,
                          size: 18,
                          color: cafe.isOpenNow
                              ? AppColors.bg
                              : AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CafeSheet extends StatelessWidget {
  const _CafeSheet({required this.cafe});

  final CafeDto cafe;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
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
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 72,
                    height: 72,
                    child: CafePhoto(url: cafe.photoUrl),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(cafe.name, style: AppText.heading(size: 18)),
                      if (cafe.address != null)
                        Text(cafe.address!,
                            style: AppText.body(
                                color: AppColors.muted, size: 12)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          StarRating(rating: cafe.rating),
                          const SizedBox(width: 6),
                          Text(cafe.rating.toStringAsFixed(1),
                              style: AppText.body(
                                  color: AppColors.amber,
                                  size: 12,
                                  weight: FontWeight.w600)),
                          const SizedBox(width: 10),
                          OpenChip(isOpen: cafe.isOpenNow),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (cafe.todayHours != null) ...[
              const SizedBox(height: 12),
              Text('⏰ ${cafe.todayHours}',
                  style:
                      AppText.body(color: AppColors.muted, size: 13)),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.amber,
                  foregroundColor: AppColors.bg,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          CafeDetailScreen(cafeId: cafe.id, cafe: cafe),
                    ),
                  );
                },
                child: Text(
                  l10n.cafeMenu,
                  style: AppText.body(
                      size: 15,
                      weight: FontWeight.w600,
                      color: AppColors.bg),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
