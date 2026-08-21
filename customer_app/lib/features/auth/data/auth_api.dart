import 'package:dio/dio.dart';

import 'models.dart';

class AuthApi {
  AuthApi(this._dio);

  final Dio _dio;

  Future<OtpRequestResult> requestOtp(String phone) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/auth/otp/request',
      data: {'phone': phone},
    );
    return OtpRequestResult.fromJson(res.data!);
  }

  Future<OtpVerifyResult> verifyOtp(String phone, String code) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/auth/otp/verify',
      data: {'phone': phone, 'code': code},
    );
    return OtpVerifyResult.fromJson(res.data!);
  }

  Future<AuthSession> register({
    required String registrationToken,
    required String name,
    required String gender,
    required int cityId,
    required String locale,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'registrationToken': registrationToken,
        'name': name,
        'gender': gender,
        'cityId': cityId,
        'locale': locale,
      },
    );
    return AuthSession.fromJson(res.data!);
  }

  Future<void> logout(String refreshToken) => _dio.post<void>(
        '/auth/logout',
        data: {'refreshToken': refreshToken},
      );

  Future<UserDto> getMe() async {
    final res = await _dio.get<Map<String, dynamic>>('/me');
    return UserDto.fromJson(res.data!);
  }

  Future<UserDto> patchMe({
    String? name,
    String? gender,
    int? cityId,
    String? locale,
    String? avatarUrl,
  }) async {
    final res = await _dio.patch<Map<String, dynamic>>('/me', data: {
      'name': ?name,
      'gender': ?gender,
      'cityId': ?cityId,
      'locale': ?locale,
      'avatarUrl': ?avatarUrl,
    });
    return UserDto.fromJson(res.data!);
  }

  Future<void> deleteMe() => _dio.delete<void>('/me');

  Future<List<CityDto>> getCities() async {
    final res = await _dio.get<List<dynamic>>('/cities');
    return res.data!
        .map((e) => CityDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<CityDto> resolveCity(double lat, double lon) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/cities/resolve',
      queryParameters: {'lat': lat, 'lon': lon},
    );
    return CityDto.fromJson(res.data!);
  }
}
