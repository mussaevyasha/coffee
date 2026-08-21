/// DTOs for the barista REST API (SPEC.md §1.4).
library;

class CafeInfo {
  const CafeInfo({required this.id, required this.name, required this.address});

  factory CafeInfo.fromJson(Map<String, dynamic> json) => CafeInfo(
        id: json['id']?.toString() ?? '',
        name: json['name'] as String? ?? '',
        address: json['address'] as String? ?? '',
      );

  final String id;
  final String name;
  final String address;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'address': address};
}

class Barista {
  const Barista({
    required this.id,
    required this.name,
    required this.role,
    required this.locale,
    this.cafe,
  });

  factory Barista.fromJson(Map<String, dynamic> json) => Barista(
        id: json['id']?.toString() ?? '',
        name: json['name'] as String? ?? '',
        role: json['role'] as String? ?? 'BARISTA',
        locale: json['locale'] as String? ?? 'ru',
        cafe: json['cafe'] is Map<String, dynamic>
            ? CafeInfo.fromJson(json['cafe'] as Map<String, dynamic>)
            : null,
      );

  final String id;
  final String name;
  final String role;
  final String locale;
  final CafeInfo? cafe;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'locale': locale,
        if (cafe != null) 'cafe': cafe!.toJson(),
      };

  Barista copyWith({String? name, String? locale}) => Barista(
        id: id,
        name: name ?? this.name,
        role: role,
        locale: locale ?? this.locale,
        cafe: cafe,
      );
}

class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.nameRu,
    required this.nameKk,
    required this.category,
    required this.isAvailable,
    this.volumeMl,
    this.extraCharge = 0,
    this.sortOrder = 0,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json['id']?.toString() ?? '',
        name: json['name'] as String? ?? json['nameRu'] as String? ?? '',
        nameRu: json['nameRu'] as String? ?? '',
        nameKk: json['nameKk'] as String? ?? '',
        category: json['category'] as String? ?? 'OTHER',
        isAvailable: json['isAvailable'] as bool? ?? true,
        volumeMl: (json['volumeMl'] as num?)?.toInt(),
        extraCharge: (json['extraCharge'] as num?)?.toInt() ?? 0,
        sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      );

  final String id;
  final String name;
  final String nameRu;
  final String nameKk;

  /// COFFEE | TEA | OTHER
  final String category;
  final bool isAvailable;
  final int? volumeMl;
  final int extraCharge;
  final int sortOrder;
}

class Allowance {
  const Allowance({
    required this.coffeesLeft,
    required this.todayUsed,
    required this.todayLimit,
  });

  factory Allowance.fromJson(Map<String, dynamic> json) => Allowance(
        coffeesLeft: (json['coffeesLeft'] as num?)?.toInt() ?? 0,
        todayUsed: (json['todayUsed'] as num?)?.toInt() ?? 0,
        todayLimit: (json['todayLimit'] as num?)?.toInt() ?? 2,
      );

  final int coffeesLeft;
  final int todayUsed;
  final int todayLimit;
}

class ScanCustomer {
  const ScanCustomer({required this.name, this.avatarUrl});

  factory ScanCustomer.fromJson(Map<String, dynamic> json) => ScanCustomer(
        name: json['name'] as String? ?? '',
        avatarUrl: json['avatarUrl'] as String?,
      );

  final String name;
  final String? avatarUrl;
}

class ScanResult {
  const ScanResult({
    required this.redemptionId,
    required this.customer,
    required this.allowance,
    required this.menu,
  });

  factory ScanResult.fromJson(Map<String, dynamic> json) => ScanResult(
        redemptionId: json['redemptionId']?.toString() ?? '',
        customer: ScanCustomer.fromJson(
            (json['customer'] as Map<String, dynamic>?) ?? const {}),
        allowance: Allowance.fromJson(
            (json['allowance'] as Map<String, dynamic>?) ?? const {}),
        menu: ((json['menu'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(MenuItem.fromJson)
            .toList(),
      );

  final String redemptionId;
  final ScanCustomer customer;
  final Allowance allowance;
  final List<MenuItem> menu;
}

class ConfirmResult {
  const ConfirmResult({
    required this.customerName,
    required this.menuItemName,
  });

  factory ConfirmResult.fromJson(Map<String, dynamic> json) => ConfirmResult(
        customerName: json['customerName'] as String? ?? '',
        menuItemName: json['menuItemName'] as String? ?? '',
      );

  final String customerName;
  final String menuItemName;
}

class TodayRedemption {
  const TodayRedemption({
    required this.id,
    required this.customerName,
    required this.menuItemName,
    required this.status,
    this.confirmedAt,
  });

  factory TodayRedemption.fromJson(Map<String, dynamic> json) =>
      TodayRedemption(
        id: json['id']?.toString() ?? '',
        customerName: json['customerName'] as String? ?? '',
        menuItemName: json['menuItemName'] as String? ?? '',
        status: json['status'] as String? ?? '',
        confirmedAt: json['confirmedAt'] != null
            ? DateTime.tryParse(json['confirmedAt'].toString())?.toLocal()
            : null,
      );

  final String id;
  final String customerName;
  final String menuItemName;

  /// PENDING | CONFIRMED | CANCELLED | EXPIRED
  final String status;
  final DateTime? confirmedAt;
}

class TodayShift {
  const TodayShift({required this.totalToday, required this.redemptions});

  /// Accepts either `{totalToday, items|redemptions: [...]}` or a bare list.
  factory TodayShift.fromResponse(dynamic data) {
    List<dynamic> rawList = const [];
    int? total;
    if (data is Map<String, dynamic>) {
      total = (data['totalToday'] as num?)?.toInt();
      final candidate = data['items'] ??
          data['redemptions'] ??
          data['content'] ??
          data['list'];
      if (candidate is List) rawList = candidate;
    } else if (data is List) {
      rawList = data;
    }
    final items = rawList
        .whereType<Map<String, dynamic>>()
        .map(TodayRedemption.fromJson)
        .toList();
    return TodayShift(
      totalToday:
          total ?? items.where((r) => r.status == 'CONFIRMED').length,
      redemptions: items,
    );
  }

  final int totalToday;
  final List<TodayRedemption> redemptions;
}
