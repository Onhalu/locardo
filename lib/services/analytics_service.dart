import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'analytics_bridge.dart' as platform;
import 'analytics_config.dart';

enum CookieConsentChoice {
  /// No choice saved yet — banner must be shown and tracking stays off.
  unknown,

  /// User explicitly accepted analytics cookies.
  granted,

  /// User explicitly rejected (or revoked) analytics cookies.
  denied,
}

/// Platform abstraction for consent persistence and GA4 event dispatch.
/// Overridden in tests with a fake bridge.
abstract class AnalyticsBridge {
  const AnalyticsBridge();

  CookieConsentChoice readConsent();

  void grant(String measurementId);

  void deny(String measurementId);

  void track(String eventName, Map<String, Object?> params);
}

class PlatformAnalyticsBridge extends AnalyticsBridge {
  const PlatformAnalyticsBridge();

  @override
  CookieConsentChoice readConsent() {
    return switch (platform.readStoredConsent()) {
      'granted' => CookieConsentChoice.granted,
      'denied' => CookieConsentChoice.denied,
      _ => CookieConsentChoice.unknown,
    };
  }

  @override
  void grant(String measurementId) =>
      platform.grantAnalyticsConsent(measurementId);

  @override
  void deny(String measurementId) =>
      platform.denyAnalyticsConsent(measurementId);

  @override
  void track(String eventName, Map<String, Object?> params) =>
      platform.sendAnalyticsEvent(eventName, params);
}

final analyticsBridgeProvider = Provider<AnalyticsBridge>(
  (ref) => const PlatformAnalyticsBridge(),
);

class AnalyticsState {
  const AnalyticsState({
    required this.choice,
    this.bannerForcedOpen = false,
  });

  final CookieConsentChoice choice;
  final bool bannerForcedOpen;

  bool get isConsented => choice == CookieConsentChoice.granted;

  bool get showBanner =>
      choice == CookieConsentChoice.unknown || bannerForcedOpen;

  AnalyticsState copyWith({
    CookieConsentChoice? choice,
    bool? bannerForcedOpen,
  }) => AnalyticsState(
    choice: choice ?? this.choice,
    bannerForcedOpen: bannerForcedOpen ?? this.bannerForcedOpen,
  );
}

class AnalyticsController extends Notifier<AnalyticsState> {
  String? _lastRoutePath;
  String? _lastSentRoutePath;

  @override
  AnalyticsState build() {
    final bridge = ref.watch(analyticsBridgeProvider);
    final stored = bridge.readConsent();
    if (stored == CookieConsentChoice.granted) {
      bridge.grant(gaMeasurementId);
    }
    return AnalyticsState(choice: stored);
  }

  void accept() {
    final bridge = ref.read(analyticsBridgeProvider);
    bridge.grant(gaMeasurementId);
    state = const AnalyticsState(
      choice: CookieConsentChoice.granted,
      bannerForcedOpen: false,
    );
    // Count the current screen once consent is granted if it wasn't sent yet.
    final path = _lastRoutePath;
    if (path != null && path != _lastSentRoutePath) {
      _sendPageView(path);
    }
  }

  void reject() {
    final bridge = ref.read(analyticsBridgeProvider);
    bridge.deny(gaMeasurementId);
    _lastSentRoutePath = null;
    state = const AnalyticsState(
      choice: CookieConsentChoice.denied,
      bannerForcedOpen: false,
    );
  }

  void openSettings() {
    state = state.copyWith(bannerForcedOpen: true);
  }

  void trackPageView(String path) {
    final normalized = path.isEmpty ? '/' : path;
    _lastRoutePath = normalized;
    if (!state.isConsented) return;
    if (normalized == _lastSentRoutePath) return;
    _sendPageView(normalized);
  }

  void _sendPageView(String path) {
    _lastSentRoutePath = path;
    ref.read(analyticsBridgeProvider).track('page_view', {
      'page_path': path,
    });
  }

  void trackGameStart({required String language}) {
    _track('game_start', {'language': language});
  }

  void trackGameOver({
    required int score,
    required String language,
    required bool timedOut,
  }) {
    _track('game_over', {
      'score': score,
      'streak': score,
      'language': language,
      'timed_out': timedOut,
    });
  }

  void trackShare({
    required String method,
    required int score,
    required String language,
  }) {
    _track('share', {
      'method': method,
      'score': score,
      'language': language,
    });
  }

  void trackSignUp({required String language}) {
    _track('sign_up', {
      'method': 'smartemailing',
      'language': language,
    });
  }

  void trackSupportClick({required String language}) {
    _track('support_click', {
      'destination': 'buymeacoffee',
      'language': language,
    });
  }

  void trackLanguageChange({required String from, required String to}) {
    if (from == to) return;
    _track('language_change', {
      'from_language': from,
      'to_language': to,
    });
  }

  void _track(String eventName, Map<String, Object?> params) {
    if (!state.isConsented) return;
    ref.read(analyticsBridgeProvider).track(eventName, params);
  }
}

final analyticsProvider = NotifierProvider<AnalyticsController, AnalyticsState>(
  AnalyticsController.new,
);
