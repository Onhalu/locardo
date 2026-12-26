import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/providers.dart';
import 'core/theme/app_theme.dart';
import 'features/game/game_screen.dart';
import 'features/info/credits_screen.dart';
import 'features/info/info_screens.dart';
import 'features/menu/menu_screen.dart';
import 'l10n/app_localizations.dart';
import 'services/analytics_service.dart';
import 'shared/widgets/cookie_consent_banner.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => const MenuScreen()),
      GoRoute(path: '/play', builder: (context, state) => const GameScreen()),
      GoRoute(
        path: '/how-to-play',
        builder: (context, state) => const HowToPlayScreen(),
      ),
      GoRoute(path: '/about', builder: (context, state) => const AboutScreen()),
      GoRoute(
        path: '/credits',
        builder: (context, state) => const CreditsScreen(),
      ),
    ],
  );

  void reportRoute() {
    final path = router.routerDelegate.currentConfiguration.uri.path;
    ref.read(analyticsProvider.notifier).trackPageView(path);
  }

  router.routerDelegate.addListener(reportRoute);
  ref.onDispose(() {
    router.routerDelegate.removeListener(reportRoute);
    router.dispose();
  });

  // Record the initial route once the provider graph has settled.
  Future.microtask(reportRoute);

  return router;
});

class LocardoApp extends ConsumerWidget {
  const LocardoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    theme: buildAppTheme(),
    themeMode: ThemeMode.light,
    locale: ref.watch(localeProvider),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    routerConfig: ref.watch(routerProvider),
    builder: (context, child) => Column(
      children: [
        if (child != null) Expanded(child: child),
        const CookieConsentBanner(),
      ],
    ),
    debugShowCheckedModeBanner: false,
  );
}
