/// Non-web / test fallback for the JS consent & GA4 bridge.
String? readStoredConsent() => null;

void grantAnalyticsConsent(String measurementId) {}

void denyAnalyticsConsent(String measurementId) {}

void sendAnalyticsEvent(String eventName, Map<String, Object?> params) {}
