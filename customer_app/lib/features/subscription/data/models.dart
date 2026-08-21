import 'package:flutter/material.dart';

import '../../../core/theme.dart';

class PlanDto {
  const PlanDto({
    required this.id,
    required this.name,
    required this.coffeesPerMonth,
    required this.priceKzt,
    this.badge,
    this.colorHex,
  });

  final String id;
  final String name;
  final int coffeesPerMonth;
  final int priceKzt;
  final String? badge;
  final String? colorHex;

  Color get color {
    final hex = colorHex;
    if (hex == null) return AppColors.amber;
    final v = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
    return v == null ? AppColors.amber : Color(0xFF000000 | v);
  }

  factory PlanDto.fromJson(Map<String, dynamic> json) => PlanDto(
        id: json['id'].toString(),
        name: (json['name'] ?? '') as String,
        coffeesPerMonth: (json['coffeesPerMonth'] as num?)?.toInt() ?? 0,
        priceKzt: (json['priceKzt'] as num?)?.toInt() ?? 0,
        badge: json['badge'] as String?,
        colorHex: json['colorHex'] as String?,
      );
}

class SubscriptionDto {
  const SubscriptionDto({
    required this.id,
    required this.plan,
    required this.status,
    this.periodStart,
    this.periodEnd,
    required this.coffeesTotal,
    required this.coffeesUsed,
    required this.coffeesLeft,
    required this.todayUsed,
    required this.todayLimit,
    required this.autoRenew,
    required this.daysLeft,
    required this.workdayToday,
  });

  final String id;
  final PlanDto plan;
  final String status;
  final DateTime? periodStart;
  final DateTime? periodEnd;
  final int coffeesTotal;
  final int coffeesUsed;
  final int coffeesLeft;
  final int todayUsed;
  final int todayLimit;
  final bool autoRenew;
  final int daysLeft;
  final bool workdayToday;

  bool get isActive => status == 'ACTIVE';

  factory SubscriptionDto.fromJson(Map<String, dynamic> json) {
    final total = (json['coffeesTotal'] as num?)?.toInt() ?? 0;
    final used = (json['coffeesUsed'] as num?)?.toInt() ?? 0;
    return SubscriptionDto(
      id: json['id'].toString(),
      plan: PlanDto.fromJson(json['plan'] as Map<String, dynamic>),
      status: (json['status'] ?? '') as String,
      periodStart: json['periodStart'] == null
          ? null
          : DateTime.tryParse(json['periodStart'].toString()),
      periodEnd: json['periodEnd'] == null
          ? null
          : DateTime.tryParse(json['periodEnd'].toString()),
      coffeesTotal: total,
      coffeesUsed: used,
      coffeesLeft: (json['coffeesLeft'] as num?)?.toInt() ?? (total - used),
      todayUsed: (json['todayUsed'] as num?)?.toInt() ?? 0,
      todayLimit: (json['todayLimit'] as num?)?.toInt() ?? 2,
      autoRenew: json['autoRenew'] as bool? ?? false,
      daysLeft: (json['daysLeft'] as num?)?.toInt() ?? 0,
      workdayToday: json['workdayToday'] as bool? ?? true,
    );
  }
}

class RedemptionDto {
  const RedemptionDto({
    required this.id,
    this.cafeName,
    this.menuItemName,
    this.confirmedAt,
  });

  final String id;
  final String? cafeName;
  final String? menuItemName;
  final DateTime? confirmedAt;

  factory RedemptionDto.fromJson(Map<String, dynamic> json) => RedemptionDto(
        id: json['id'].toString(),
        cafeName: json['cafeName'] as String?,
        menuItemName: json['menuItemName'] as String?,
        confirmedAt: json['confirmedAt'] == null
            ? null
            : DateTime.tryParse(json['confirmedAt'].toString()),
      );
}

class StatsDto {
  const StatsDto({
    this.coffeesUsed = 0,
    this.coffeesLeft = 0,
    this.daysLeft = 0,
    this.cafesVisited = 0,
    this.currentStreakDays = 0,
  });

  final int coffeesUsed;
  final int coffeesLeft;
  final int daysLeft;
  final int cafesVisited;
  final int currentStreakDays;

  factory StatsDto.fromJson(Map<String, dynamic> json) => StatsDto(
        coffeesUsed: (json['coffeesUsed'] as num?)?.toInt() ?? 0,
        coffeesLeft: (json['coffeesLeft'] as num?)?.toInt() ?? 0,
        daysLeft: (json['daysLeft'] as num?)?.toInt() ?? 0,
        cafesVisited: (json['cafesVisited'] as num?)?.toInt() ?? 0,
        currentStreakDays:
            (json['currentStreakDays'] as num?)?.toInt() ?? 0,
      );
}

class QrTokenDto {
  const QrTokenDto({
    required this.token,
    this.expiresAt,
    this.ttlSeconds = 40,
    this.refreshInSeconds = 30,
  });

  final String token;
  final DateTime? expiresAt;
  final int ttlSeconds;
  final int refreshInSeconds;

  factory QrTokenDto.fromJson(Map<String, dynamic> json) => QrTokenDto(
        token: (json['token'] ?? '') as String,
        expiresAt: json['expiresAt'] == null
            ? null
            : DateTime.tryParse(json['expiresAt'].toString()),
        ttlSeconds: (json['ttlSeconds'] as num?)?.toInt() ?? 40,
        refreshInSeconds: (json['refreshInSeconds'] as num?)?.toInt() ?? 30,
      );
}
