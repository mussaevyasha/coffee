import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/providers.dart';
import '../data/cafes_api.dart';
import '../data/models.dart';

final cafesApiProvider = Provider<CafesApi>(
  (ref) => CafesApi(ref.watch(dioProvider)),
);

/// Cafe list filter (record — value equality works for provider families).
typedef CafeQuery = ({
  String filter, // all | open | top | favorites
  String search,
});

/// Best-effort user position; null when permission/service unavailable.
final userPositionProvider = FutureProvider<Position?>((ref) async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
    ).timeout(const Duration(seconds: 8));
  } catch (_) {
    return null;
  }
});

final cafesListProvider = FutureProvider.autoDispose
    .family<List<CafeDto>, CafeQuery>((ref, query) async {
  final api = ref.watch(cafesApiProvider);
  final position = await ref.watch(userPositionProvider.future);
  return api.list(
    lat: position?.latitude,
    lon: position?.longitude,
    openNow: query.filter == 'open' ? true : null,
    minRating: query.filter == 'top' ? 4.7 : null,
    favorites: query.filter == 'favorites' ? true : null,
    sort: position != null ? 'distance' : 'rating',
    search: query.search,
  );
});

final cafeDetailProvider =
    FutureProvider.autoDispose.family<CafeDetailDto, String>(
  (ref, id) => ref.watch(cafesApiProvider).detail(id),
);

final cafeReviewsProvider =
    FutureProvider.autoDispose.family<List<ReviewDto>, String>(
  (ref, id) => ref.watch(cafesApiProvider).reviews(id),
);
