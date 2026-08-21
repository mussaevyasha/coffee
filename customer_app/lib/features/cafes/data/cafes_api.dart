import 'package:dio/dio.dart';

import 'models.dart';

class CafesApi {
  CafesApi(this._dio);

  final Dio _dio;

  Future<List<CafeDto>> list({
    int? cityId,
    double? lat,
    double? lon,
    bool? openNow,
    double? minRating,
    bool? favorites,
    String? sort,
    String? search,
  }) async {
    final res = await _dio.get<List<dynamic>>('/cafes', queryParameters: {
      'cityId': ?cityId,
      'lat': ?lat,
      'lon': ?lon,
      if (openNow == true) 'openNow': true,
      'minRating': ?minRating,
      if (favorites == true) 'favorites': true,
      'sort': ?sort,
      if (search != null && search.isNotEmpty) 'search': search,
    });
    return res.data!
        .map((e) => CafeDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<CafeDetailDto> detail(String id) async {
    final res = await _dio.get<Map<String, dynamic>>('/cafes/$id');
    return CafeDetailDto.fromJson(res.data!);
  }

  Future<void> setFavorite(String id, bool favorite) => favorite
      ? _dio.put<void>('/cafes/$id/favorite')
      : _dio.delete<void>('/cafes/$id/favorite');

  Future<List<ReviewDto>> reviews(String id) async {
    final res = await _dio.get<List<dynamic>>('/cafes/$id/reviews');
    return res.data!
        .map((e) => ReviewDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> postReview(String id, int rating, String text) =>
      _dio.post<void>('/cafes/$id/reviews',
          data: {'rating': rating, 'text': text});
}
