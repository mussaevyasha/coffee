import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/models.dart';

class MenuRepository {
  MenuRepository(this._api);

  final ApiClient _api;

  /// GET /barista/menu.
  Future<List<MenuItem>> list() async {
    try {
      final res = await _api.dio.get<dynamic>('/barista/menu');
      final data = res.data;
      final rawList = data is List
          ? data
          : (data is Map<String, dynamic> && data['items'] is List
              ? data['items'] as List
              : const <dynamic>[]);
      final items = rawList
          .whereType<Map<String, dynamic>>()
          .map(MenuItem.fromJson)
          .toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      return items;
    } on Object catch (e) {
      throw toApiException(e);
    }
  }

  /// POST /barista/menu.
  Future<void> create({
    required String nameRu,
    required String nameKk,
    required String category,
    int? volumeMl,
    int? extraCharge,
  }) async {
    try {
      await _api.dio.post<dynamic>('/barista/menu', data: {
        'nameRu': nameRu,
        'nameKk': nameKk,
        'category': category,
        'volumeMl': ?volumeMl,
        'extraCharge': ?extraCharge,
      });
    } on Object catch (e) {
      throw toApiException(e);
    }
  }

  /// PATCH /barista/menu/{id}.
  Future<void> update(String id, Map<String, dynamic> fields) async {
    try {
      await _api.dio.patch<dynamic>('/barista/menu/$id', data: fields);
    } on Object catch (e) {
      throw toApiException(e);
    }
  }

  /// DELETE /barista/menu/{id}.
  Future<void> delete(String id) async {
    try {
      await _api.dio.delete<dynamic>('/barista/menu/$id');
    } on Object catch (e) {
      throw toApiException(e);
    }
  }
}

final menuRepositoryProvider = Provider<MenuRepository>(
  (ref) => MenuRepository(ref.watch(apiClientProvider)),
);

final menuListProvider = FutureProvider.autoDispose<List<MenuItem>>(
  (ref) => ref.watch(menuRepositoryProvider).list(),
);
