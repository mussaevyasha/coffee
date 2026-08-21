import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api_client.dart';
import 'core/storage.dart';
import 'features/auth/auth_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  const secure = FlutterSecureStorage();
  final storage = AppStorage(secure, prefs);
  await storage.init();

  late final ProviderContainer container;
  final api = ApiClient(
    storage,
    onSessionExpired: () =>
        container.read(authControllerProvider.notifier).onSessionExpired(),
  );
  container = ProviderContainer(
    overrides: [
      appStorageProvider.overrideWithValue(storage),
      apiClientProvider.overrideWithValue(api),
    ],
  );

  final cachedLocale = storage.cachedLocale;
  if (cachedLocale == 'ru' || cachedLocale == 'kk') {
    container.read(localeProvider.notifier).state = Locale(cachedLocale!);
  }
  api.localeCode = container.read(localeProvider).languageCode;

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const BrewclubBaristaApp(),
    ),
  );
}
