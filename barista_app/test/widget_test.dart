import 'package:flutter_test/flutter_test.dart';

import 'package:brewclub_barista/core/models.dart';

void main() {
  test('TodayShift parses bare list responses', () {
    final shift = TodayShift.fromResponse([
      {
        'id': '1',
        'customerName': 'Айгерим',
        'menuItemName': 'Капучино',
        'status': 'CONFIRMED',
        'confirmedAt': '2026-08-21T09:15:00Z',
      },
      {
        'id': '2',
        'customerName': 'Дамир',
        'menuItemName': '',
        'status': 'CANCELLED',
      },
    ]);
    expect(shift.redemptions.length, 2);
    expect(shift.totalToday, 1);
  });

  test('ScanResult parses spec payload', () {
    final result = ScanResult.fromJson({
      'redemptionId': 'r-1',
      'customer': {'name': 'Айгерим', 'avatarUrl': null},
      'allowance': {'coffeesLeft': 16, 'todayUsed': 1, 'todayLimit': 2},
      'menu': [
        {
          'id': 'm-1',
          'name': 'Раф',
          'nameRu': 'Раф',
          'nameKk': 'Раф',
          'category': 'COFFEE',
          'volumeMl': 300,
          'extraCharge': 200,
          'isAvailable': true,
        },
      ],
    });
    expect(result.redemptionId, 'r-1');
    expect(result.allowance.coffeesLeft, 16);
    expect(result.menu.single.extraCharge, 200);
  });
}
