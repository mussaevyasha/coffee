import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/auth_api.dart';
import '../data/models.dart';

final authApiProvider = Provider<AuthApi>(
  (ref) => AuthApi(ref.watch(dioProvider)),
);

final citiesProvider = FutureProvider<List<CityDto>>(
  (ref) => ref.watch(authApiProvider).getCities(),
);

// ─── Locale ──────────────────────────────────────────────────────────────────

class LocaleController extends StateNotifier<Locale> {
  LocaleController(this.ref)
      : super(Locale(ref.read(appPrefsProvider).locale ?? 'ru'));

  final Ref ref;

  /// Sets the app locale, persists locally and (if logged in) to the backend.
  Future<void> setLocale(String code, {bool syncBackend = true}) async {
    if (state.languageCode == code) return;
    state = Locale(code);
    await ref.read(appPrefsProvider).setLocale(code);
    if (syncBackend &&
        ref.read(authControllerProvider).status == AuthStatus.loggedIn) {
      try {
        final user = await ref.read(authApiProvider).patchMe(locale: code);
        ref.read(authControllerProvider.notifier).updateUser(user);
      } catch (_) {
        // Keep local change even when the backend is unreachable.
      }
    }
  }
}

final localeControllerProvider =
    StateNotifierProvider<LocaleController, Locale>(LocaleController.new);

// ─── Auth state ──────────────────────────────────────────────────────────────

enum AuthStatus { unknown, loggedOut, loggedIn }

class AuthState {
  const AuthState(this.status, {this.user});

  final AuthStatus status;
  final UserDto? user;

  AuthState copyWith({AuthStatus? status, UserDto? user}) =>
      AuthState(status ?? this.status, user: user ?? this.user);
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this.ref) : super(const AuthState(AuthStatus.unknown));

  final Ref ref;

  AuthApi get _api => ref.read(authApiProvider);

  /// Called at startup: valid cached tokens → straight to Main.
  Future<void> bootstrap() async {
    final tokens = ref.read(tokenStorageProvider);
    final access = await tokens.accessToken;
    final refresh = await tokens.refreshToken;
    if (access == null && refresh == null) {
      state = const AuthState(AuthStatus.loggedOut);
      return;
    }
    try {
      final user = await _api.getMe();
      _applyUserLocale(user);
      state = AuthState(AuthStatus.loggedIn, user: user);
    } catch (_) {
      await tokens.clear();
      state = const AuthState(AuthStatus.loggedOut);
    }
  }

  Future<void> completeLogin(AuthSession session) async {
    await ref.read(tokenStorageProvider).saveTokens(
          access: session.accessToken,
          refresh: session.refreshToken,
        );
    _applyUserLocale(session.user);
    state = AuthState(AuthStatus.loggedIn, user: session.user);
  }

  void _applyUserLocale(UserDto user) {
    final locale = user.locale;
    if (locale != null && (locale == 'ru' || locale == 'kk')) {
      ref
          .read(localeControllerProvider.notifier)
          .setLocale(locale, syncBackend: false);
    }
  }

  void updateUser(UserDto user) {
    if (state.status == AuthStatus.loggedIn) {
      state = AuthState(AuthStatus.loggedIn, user: user);
    }
  }

  Future<void> logout() async {
    final tokens = ref.read(tokenStorageProvider);
    final refresh = await tokens.refreshToken;
    if (refresh != null) {
      try {
        await _api.logout(refresh);
      } catch (_) {}
    }
    await tokens.clear();
    state = const AuthState(AuthStatus.loggedOut);
  }

  Future<void> deleteAccount() async {
    await _api.deleteMe();
    await ref.read(tokenStorageProvider).clear();
    state = const AuthState(AuthStatus.loggedOut);
  }

  /// Refresh failed inside the interceptor — drop to the auth screen.
  void forceLogout() {
    if (state.status != AuthStatus.loggedOut) {
      state = const AuthState(AuthStatus.loggedOut);
    }
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>(AuthController.new);
