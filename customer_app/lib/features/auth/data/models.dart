class CityDto {
  const CityDto({
    required this.id,
    required this.name,
    this.nameRu,
    this.nameKk,
    this.lat,
    this.lon,
  });

  final int id;
  final String name;
  final String? nameRu;
  final String? nameKk;
  final double? lat;
  final double? lon;

  factory CityDto.fromJson(Map<String, dynamic> json) => CityDto(
        id: (json['id'] as num).toInt(),
        name: (json['name'] ?? json['nameRu'] ?? '') as String,
        nameRu: json['nameRu'] as String?,
        nameKk: json['nameKk'] as String?,
        lat: (json['lat'] as num?)?.toDouble(),
        lon: (json['lon'] as num?)?.toDouble(),
      );
}

class UserDto {
  const UserDto({
    required this.id,
    required this.phone,
    required this.name,
    this.gender,
    this.city,
    this.locale,
    this.avatarUrl,
  });

  final String id;
  final String phone;
  final String name;
  final String? gender; // MALE | FEMALE
  final CityDto? city;
  final String? locale; // ru | kk
  final String? avatarUrl;

  factory UserDto.fromJson(Map<String, dynamic> json) => UserDto(
        id: json['id'].toString(),
        phone: (json['phone'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        gender: json['gender'] as String?,
        city: json['city'] == null
            ? null
            : CityDto.fromJson(json['city'] as Map<String, dynamic>),
        locale: json['locale'] as String?,
        avatarUrl: json['avatarUrl'] as String?,
      );
}

class OtpRequestResult {
  const OtpRequestResult({
    required this.ttlSeconds,
    required this.resendAfterSeconds,
    this.devCode,
  });

  final int ttlSeconds;
  final int resendAfterSeconds;
  final String? devCode;

  factory OtpRequestResult.fromJson(Map<String, dynamic> json) =>
      OtpRequestResult(
        ttlSeconds: (json['ttlSeconds'] as num?)?.toInt() ?? 300,
        resendAfterSeconds: (json['resendAfterSeconds'] as num?)?.toInt() ?? 45,
        devCode: json['devCode']?.toString(),
      );
}

class OtpVerifyResult {
  const OtpVerifyResult({
    required this.status,
    this.accessToken,
    this.refreshToken,
    this.user,
    this.registrationToken,
  });

  final String status; // OK | NEW_USER
  final String? accessToken;
  final String? refreshToken;
  final UserDto? user;
  final String? registrationToken;

  bool get isNewUser => status == 'NEW_USER';

  factory OtpVerifyResult.fromJson(Map<String, dynamic> json) =>
      OtpVerifyResult(
        status: (json['status'] ?? 'OK') as String,
        accessToken: json['accessToken'] as String?,
        refreshToken: json['refreshToken'] as String?,
        user: json['user'] == null
            ? null
            : UserDto.fromJson(json['user'] as Map<String, dynamic>),
        registrationToken: json['registrationToken'] as String?,
      );
}

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final UserDto user;

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
        accessToken: json['accessToken'] as String,
        refreshToken: json['refreshToken'] as String,
        user: UserDto.fromJson(json['user'] as Map<String, dynamic>),
      );
}
