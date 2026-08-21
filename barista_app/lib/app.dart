import 'package:brewclub_barista/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/api_client.dart';
import 'core/storage.dart';
import 'core/theme.dart';
import 'features/auth/auth_providers.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/splash_screen.dart';
import 'features/home/main_scaffold.dart';

class BrewclubBaristaApp extends ConsumerStatefulWidget {
  const BrewclubBaristaApp({super.key});

  @override
  ConsumerState<BrewclubBaristaApp> createState() =>
      _BrewclubBaristaAppState();
}

class _BrewclubBaristaAppState extends ConsumerState<BrewclubBaristaApp> {
  bool _splashDone = false;

  @override
  void initState() {
    super.initState();
    // Splash runs for ~2.5 s while the session restores in parallel.
    Future<void>.delayed(const Duration(milliseconds: 2500)).then((_) {
      if (mounted) setState(() => _splashDone = true);
    });
    Future.microtask(
      () => ref.read(authControllerProvider.notifier).restoreSession(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final auth = ref.watch(authControllerProvider);

    // Keep Accept-Language in sync with the UI locale.
    ref.listen(localeProvider, (_, next) {
      ref.read(apiClientProvider).localeCode = next.languageCode;
    });

    // After login/restore, adopt the barista's stored locale once.
    ref.listen(authControllerProvider, (prev, next) {
      if (prev?.status != AuthStatus.authenticated &&
          next.status == AuthStatus.authenticated) {
        final baristaLocale = next.barista?.locale;
        if (baristaLocale != null &&
            (baristaLocale == 'ru' || baristaLocale == 'kk') &&
            baristaLocale != ref.read(localeProvider).languageCode) {
          ref.read(localeProvider.notifier).state = Locale(baristaLocale);
          ref.read(apiClientProvider).localeCode = baristaLocale;
          ref.read(appStorageProvider).saveLocale(baristaLocale);
        }
      }
    });

    final Widget home;
    if (!_splashDone || auth.status == AuthStatus.unknown) {
      home = const SplashScreen();
    } else if (auth.status == AuthStatus.authenticated) {
      home = const MainScaffold();
    } else {
      home = const LoginScreen();
    }

    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildBaristaTheme(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: home,
      ),
    );
  }
}
