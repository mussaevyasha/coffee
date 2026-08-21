import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/models.dart';
import '../../core/storage.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

class AuthState {
  const AuthState({required this.status, this.barista});

  final AuthStatus status;
  final Barista? barista;

  AuthState copyWith({AuthStatus? status, Barista? barista}) =>
      AuthState(status: status ?? this.status, barista: barista ?? this.barista);
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._ref)
      : super(const AuthState(status: AuthStatus.unknown));

  final Ref _ref;

  ApiClient get _api => _ref.read(apiClientProvider);
  AppStorage get _storage => _ref.read(appStorageProvider);

  /// Splash: try cached refresh token → main, else login.
  Future<void> restoreSession() async {
    final refresh = await _storage.readRefreshToken();
    if (refresh == null) {
      state = const AuthState(status: AuthStatus.unauthenticated);
      return;
    }
    try {
      final res = await _api.dio.post<Map<String, dynamic>>(
        '/barista/auth/refresh',
        data: {'refreshToken': refresh},
      );
      final body = res.data ?? const {};
      final access = body['accessToken'] as String?;
      final newRefresh = body['refreshToken'] as String?;
      if (access == null || newRefresh == null) {
        await logout(callServer: false);
        return;
      }
      await _storage.saveTokens(access: access, refresh: newRefresh);
      Barista? barista;
      final baristaJson = body['barista'];
      if (baristaJson is Map<String, dynamic>) {
        barista = Barista.fromJson(baristaJson);
        await _storage.saveBarista(baristaJson);
      } else {
        final cached = await _storage.readBarista();
        if (cached != null) barista = Barista.fromJson(cached);
        barista ??= await _fetchMe();
      }
      state = AuthState(status: AuthStatus.authenticated, barista: barista);
    } on Object catch (e) {
      final apiError = toApiException(e);
      if (apiError.isNetwork) {
        // Offline: keep tokens, let the user in with the cached profile.
        final cached = await _storage.readBarista();
        if (cached != null) {
          await _storage.init();
          state = AuthState(
            status: AuthStatus.authenticated,
            barista: Barista.fromJson(cached),
          );
          return;
        }
      }
      await logout(callServer: false);
    }
  }

  Future<Barista?> _fetchMe() async {
    try {
      final res = await _api.dio.get<Map<String, dynamic>>('/barista/me');
      final data = res.data;
      if (data == null) return null;
      await _storage.saveBarista(data);
      return Barista.fromJson(data);
    } on Object {
      return null;
    }
  }

  /// POST /barista/auth/login. Throws [ApiException] on failure.
  Future<void> login({required String phone, required String password}) async {
    try {
      final res = await _api.dio.post<Map<String, dynamic>>(
        '/barista/auth/login',
        data: {'phone': phone, 'password': password},
      );
      final body = res.data ?? const {};
      final access = body['accessToken'] as String?;
      final refresh = body['refreshToken'] as String?;
      if (access == null || refresh == null) {
        throw const ApiException(code: 'UNKNOWN');
      }
      await _storage.saveTokens(access: access, refresh: refresh);
      Barista? barista;
      final baristaJson = body['barista'];
      if (baristaJson is Map<String, dynamic>) {
        barista = Barista.fromJson(baristaJson);
        await _storage.saveBarista(baristaJson);
      }
      state = AuthState(status: AuthStatus.authenticated, barista: barista);
    } on Object catch (e) {
      throw toApiException(e);
    }
  }

  /// PATCH /barista/me {locale} — persists language choice to backend.
  Future<void> updateLocale(String locale) async {
    final current = state.barista;
    if (current != null) {
      state = state.copyWith(barista: current.copyWith(locale: locale));
      await _storage.saveBarista(current.copyWith(locale: locale).toJson());
    }
    try {
      await _api.dio
          .patch<Map<String, dynamic>>('/barista/me', data: {'locale': locale});
    } on Object {
      // Locale stays applied locally; backend sync is best-effort.
    }
  }

  Future<void> logout({bool callServer = true}) async {
    if (callServer) {
      final refresh = await _storage.readRefreshToken();
      if (refresh != null) {
        try {
          await _api.dio.post<void>(
            '/barista/auth/logout',
            data: {'refreshToken': refresh},
          );
        } on Object {
          // Best effort — clear local state regardless.
        }
      }
    }
    await _storage.clearAuth();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// Called by the dio interceptor when refresh fails on a 401.
  void onSessionExpired() {
    if (state.status != AuthStatus.authenticated) return;
    _storage.clearAuth();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>(AuthController.new);

/// Current UI locale. Seeded from prefs cache in main().
final localeProvider = StateProvider<Locale>((ref) => const Locale('ru'));
