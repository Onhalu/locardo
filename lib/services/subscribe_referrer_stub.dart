import 'smart_emailing_config.dart';

/// VM / tests: no browser location, so use the public game URL.
String currentSubscribeReferrer() => smartEmailingReferrerFallback;
