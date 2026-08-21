import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Secure token + cached barista profile storage.
class AppStorage {
  AppStorage(this._secure, this._prefs);

  static const _kAccess = 'access_token';
  static const _kRefresh = 'refresh_token';
  static const _kBarista = 'barista_json';
  static const _kLocale = 'locale';

  final FlutterSecureStorage _secure;
  final SharedPreferences _prefs;

  String? _accessToken;

  String? get accessToken => _accessToken;

  Future<void> init() async {
    _accessToken = await _secure.read(key: _kAccess);
  }

  Future<String?> readRefreshToken() => _secure.read(key: _kRefresh);

  Future<void> saveTokens({
    required String access,
    required String refresh,
  }) async {
    _accessToken = access;
    await _secure.write(key: _kAccess, value: access);
    await _secure.write(key: _kRefresh, value: refresh);
  }

  Future<void> saveBarista(Map<String, dynamic> json) =>
      _secure.write(key: _kBarista, value: jsonEncode(json));

  Future<Map<String, dynamic>?> readBarista() async {
    final raw = await _secure.read(key: _kBarista);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } on FormatException {
      return null;
    }
  }

  Future<void> clearAuth() async {
    _accessToken = null;
    await _secure.delete(key: _kAccess);
    await _secure.delete(key: _kRefresh);
    await _secure.delete(key: _kBarista);
  }

  String? get cachedLocale => _prefs.getString(_kLocale);

  Future<void> saveLocale(String locale) => _prefs.setString(_kLocale, locale);
}

/// Overridden in main() with an initialized instance.
final appStorageProvider = Provider<AppStorage>(
  (ref) => throw UnimplementedError('appStorageProvider must be overridden'),
);
