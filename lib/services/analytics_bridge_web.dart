import 'dart:convert';
import 'dart:js_interop';

@JS('locardoConsent.get')
external JSString _consentGet();

@JS('locardoConsent.grant')
external void _consentGrant(JSString measurementId);

@JS('locardoConsent.deny')
external void _consentDeny(JSString measurementId);

@JS('locardoTrack')
external void _track(JSString eventName, JSString paramsJson);

String? readStoredConsent() {
  final value = _consentGet().toDart.trim();
  return value.isEmpty ? null : value;
}

void grantAnalyticsConsent(String measurementId) {
  _consentGrant(measurementId.toJS);
}

void denyAnalyticsConsent(String measurementId) {
  _consentDeny(measurementId.toJS);
}

void sendAnalyticsEvent(String eventName, Map<String, Object?> params) {
  _track(eventName.toJS, jsonEncode(params).toJS);
}
