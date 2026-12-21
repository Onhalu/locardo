import 'dart:js_interop';

import 'smart_emailing_config.dart';

@JS('window.location.href')
external JSString get _locationHref;

/// Current page URL for the SmartEmailing `referrer` field.
String currentSubscribeReferrer() {
  final href = _locationHref.toDart.trim();
  return href.isEmpty ? smartEmailingReferrerFallback : href;
}
