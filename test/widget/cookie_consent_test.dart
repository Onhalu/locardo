import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/services/analytics_config.dart';
import 'package:locardo/services/analytics_service.dart';
import 'package:locardo/shared/widgets/site_footer.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets(
    'shows localized banner when consent is unknown and sends nothing before choice',
    (tester) async {
      for (final entry in {
        'cs': ('Přijmout', 'Odmítnout', 'Ochrana osobních údajů'),
        'en': ('Accept', 'Reject', 'Privacy policy'),
        'de': ('Akzeptieren', 'Ablehnen', 'Datenschutz'),
      }.entries) {
        final bridge = FakeAnalyticsBridge(stored: CookieConsentChoice.unknown);
        await pumpLocardo(
          tester,
          size: const Size(390, 740),
          languageCode: entry.key,
          analyticsBridge: bridge,
        );

        expect(find.byKey(const Key('cookie-consent-banner')), findsOneWidget);
        expect(find.text(entry.value.$1), findsOneWidget);
        expect(find.text(entry.value.$2), findsOneWidget);
        expect(find.text(entry.value.$3), findsOneWidget);
        expect(bridge.grantedIds, isEmpty);
        expect(bridge.deniedIds, isEmpty);
        expect(bridge.events, isEmpty);

        // Equal-weight buttons: same height and width.
        final acceptRect = tester.getRect(find.byKey(const Key('cookie-accept')));
        final rejectRect = tester.getRect(find.byKey(const Key('cookie-reject')));
        expect(acceptRect.height, closeTo(rejectRect.height, 0.5));
        expect(acceptRect.width, closeTo(rejectRect.width, 1.0));

        // Banner never overlaps the bottom support pill or footer on mobile.
        final bannerRect = tester.getRect(
          find.byKey(const Key('cookie-consent-banner')),
        );
        final supportRect = tester.getRect(find.byKey(const Key('support-link')));
        final footerRect = tester.getRect(find.byType(SiteFooter));
        expect(bannerRect.overlaps(supportRect), isFalse);
        expect(bannerRect.overlaps(footerRect), isFalse);
      }
    },
  );

  testWidgets('rejecting persists denial and blocks all tracking', (
    tester,
  ) async {
    final bridge = FakeAnalyticsBridge(stored: CookieConsentChoice.unknown);
    await pumpLocardo(
      tester,
      size: const Size(1280, 800),
      analyticsBridge: bridge,
    );

    await tester.tap(find.byKey(const Key('cookie-reject')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('cookie-consent-banner')), findsNothing);
    expect(bridge.deniedIds, [gaMeasurementId]);
    expect(bridge.grantedIds, isEmpty);
    expect(bridge.events, isEmpty);

    // Trigger route change and game_start — nothing should be tracked.
    await tester.tap(find.text('Hrát'));
    await tester.pumpAndSettle();
    expect(bridge.events, isEmpty);
  });

  testWidgets(
    'accepting grants consent, tracks events, and credits link allows revoking',
    (tester) async {
      final bridge = FakeAnalyticsBridge(stored: CookieConsentChoice.unknown);
      await pumpLocardo(
        tester,
        size: const Size(1280, 800),
        analyticsBridge: bridge,
      );

      await tester.tap(find.byKey(const Key('cookie-accept')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('cookie-consent-banner')), findsNothing);
      expect(bridge.grantedIds, [gaMeasurementId]);
      expect(
        bridge.events.any(
          (e) => e.name == 'page_view' && e.params['page_path'] == '/',
        ),
        isTrue,
      );

      // Navigate to About -> Credits and verify page_view fires.
      await tester.tap(find.text('O hře'));
      await tester.pumpAndSettle();
      expect(
        bridge.events.any(
          (e) => e.name == 'page_view' && e.params['page_path'] == '/about',
        ),
        isTrue,
      );

      await tester.tap(find.byKey(const Key('about-credits-link')));
      await tester.pumpAndSettle();
      expect(
        bridge.events.any(
          (e) => e.name == 'page_view' && e.params['page_path'] == '/credits',
        ),
        isTrue,
      );

      // Reopen banner via "Nastavení cookies" on Credits screen and revoke.
      final cookieSettings = find.byKey(
        const Key('credits-cookie-settings-link'),
      );
      expect(cookieSettings, findsOneWidget);
      await tester.tap(cookieSettings);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('cookie-consent-banner')), findsOneWidget);
      await tester.tap(find.byKey(const Key('cookie-reject')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('cookie-consent-banner')), findsNothing);
      expect(bridge.deniedIds, [gaMeasurementId]);

      final countAfterRevoke = bridge.events.length;
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(bridge.events.length, countAfterRevoke);
    },
  );

  testWidgets('returning consented user activates GA4 without banner', (
    tester,
  ) async {
    final bridge = FakeAnalyticsBridge(stored: CookieConsentChoice.granted);
    await pumpLocardo(
      tester,
      size: const Size(1280, 800),
      analyticsBridge: bridge,
    );

    expect(find.byKey(const Key('cookie-consent-banner')), findsNothing);
    expect(bridge.grantedIds, [gaMeasurementId]);
    expect(
      bridge.events.any(
        (e) => e.name == 'page_view' && e.params['page_path'] == '/',
      ),
      isTrue,
    );

    // Language switch & game start are tracked.
    await tester.tap(find.byTooltip('English'));
    await tester.pumpAndSettle();
    expect(
      bridge.events.any(
        (e) =>
            e.name == 'language_change' &&
            e.params['from_language'] == 'cs' &&
            e.params['to_language'] == 'en',
      ),
      isTrue,
    );

    await tester.tap(find.text('Play'));
    await tester.pumpAndSettle();
    expect(
      bridge.events.any(
        (e) => e.name == 'game_start' && e.params['language'] == 'en',
      ),
      isTrue,
    );
  });
}
