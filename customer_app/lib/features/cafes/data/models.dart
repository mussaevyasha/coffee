class CafeDto {
  const CafeDto({
    required this.id,
    required this.name,
    this.description,
    this.address,
    this.lat,
    this.lon,
    this.photoUrl,
    this.tags = const [],
    this.rating = 0,
    this.ratingCount = 0,
    this.isOpenNow = false,
    this.todayHours,
    this.distanceKm,
    this.isFavorite = false,
  });

  final String id;
  final String name;
  final String? description;
  final String? address;
  final double? lat;
  final double? lon;
  final String? photoUrl;
  final List<String> tags;
  final double rating;
  final int ratingCount;
  final bool isOpenNow;
  final String? todayHours;
  final double? distanceKm;
  final bool isFavorite;

  factory CafeDto.fromJson(Map<String, dynamic> json) => CafeDto(
        id: json['id'].toString(),
        name: (json['name'] ?? '') as String,
        description: json['description'] as String?,
        address: json['address'] as String?,
        lat: (json['lat'] as num?)?.toDouble(),
        lon: (json['lon'] as num?)?.toDouble(),
        photoUrl: json['photoUrl'] as String?,
        tags: (json['tags'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
        rating: (json['rating'] as num?)?.toDouble() ?? 0,
        ratingCount: (json['ratingCount'] as num?)?.toInt() ?? 0,
        isOpenNow: json['isOpenNow'] as bool? ?? false,
        todayHours: json['todayHours'] as String?,
        distanceKm: (json['distanceKm'] as num?)?.toDouble(),
        isFavorite: json['isFavorite'] as bool? ?? false,
      );
}

class CafeHourDto {
  const CafeHourDto({
    required this.dayOfWeek,
    this.opensAt,
    this.closesAt,
    this.isClosed = false,
  });

  final int dayOfWeek; // 1–7 ISO
  final String? opensAt;
  final String? closesAt;
  final bool isClosed;

  factory CafeHourDto.fromJson(Map<String, dynamic> json) => CafeHourDto(
        dayOfWeek: (json['dayOfWeek'] as num).toInt(),
        opensAt: json['opensAt'] as String?,
        closesAt: json['closesAt'] as String?,
        isClosed: json['isClosed'] as bool? ?? false,
      );
}

class MenuItemDto {
  const MenuItemDto({
    required this.id,
    required this.name,
    required this.category,
    this.volumeMl,
    this.extraCharge = 0,
    this.isAvailable = true,
  });

  final String id;
  final String name;
  final String category; // COFFEE | TEA | OTHER
  final int? volumeMl;
  final int extraCharge;
  final bool isAvailable;

  factory MenuItemDto.fromJson(Map<String, dynamic> json) => MenuItemDto(
        id: json['id'].toString(),
        name: (json['name'] ?? json['nameRu'] ?? '') as String,
        category: (json['category'] ?? 'OTHER') as String,
        volumeMl: (json['volumeMl'] as num?)?.toInt(),
        extraCharge: (json['extraCharge'] as num?)?.toInt() ?? 0,
        isAvailable: json['isAvailable'] as bool? ?? true,
      );
}

class CafeDetailDto {
  const CafeDetailDto({
    required this.cafe,
    this.hours = const [],
    this.menu = const [],
  });

  final CafeDto cafe;
  final List<CafeHourDto> hours;
  final List<MenuItemDto> menu;

  factory CafeDetailDto.fromJson(Map<String, dynamic> json) => CafeDetailDto(
        cafe: CafeDto.fromJson(json),
        hours: (json['hours'] as List<dynamic>? ?? [])
            .map((e) => CafeHourDto.fromJson(e as Map<String, dynamic>))
            .toList(),
        menu: (json['menu'] as List<dynamic>? ?? [])
            .map((e) => MenuItemDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class ReviewDto {
  const ReviewDto({
    required this.id,
    required this.userName,
    required this.rating,
    this.text,
    this.createdAt,
  });

  final String id;
  final String userName;
  final int rating;
  final String? text;
  final DateTime? createdAt;

  factory ReviewDto.fromJson(Map<String, dynamic> json) => ReviewDto(
        id: json['id'].toString(),
        userName: (json['userName'] ?? '') as String,
        rating: (json['rating'] as num?)?.toInt() ?? 0,
        text: json['text'] as String?,
        createdAt: json['createdAt'] == null
            ? null
            : DateTime.tryParse(json['createdAt'].toString()),
      );
}
