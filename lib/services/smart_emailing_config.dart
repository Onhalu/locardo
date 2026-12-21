/// Public SmartEmailing webform settings for the Locardo list.
///
/// Drop in the HTML `action` URL and any extra hidden fields from the
/// SmartEmailing "Vložit do stránky → HTML" snippet. No API key belongs here.
///
/// Contact list: **Locardo**, ID **101**.
///
/// TODO: paste the real public webform `action` URL into
/// [smartEmailingFormActionUrl] (or pass
/// `--dart-define=LOCARDO_SMARTEMAILING_FORM_ACTION=https://app.smartemailing.cz/public/web-forms/...`).
/// Until then the game-over form stays disabled with a clear "not connected"
/// error.
library;

/// Public webform POST target. Empty until the owner sends the HTML snippet.
const smartEmailingFormActionUrl = String.fromEnvironment(
  'LOCARDO_SMARTEMAILING_FORM_ACTION',
  defaultValue: '',
);

/// SmartEmailing system e-mail field used by HTML webforms.
const smartEmailingEmailFieldName = 'fields[df_emailaddress]';

/// Optional GDPR / purpose checkbox field. Leave empty until the live form
/// HTML names the checkbox (often `fields[purpose_…]` or a custom field).
const smartEmailingConsentFieldName = String.fromEnvironment(
  'LOCARDO_SMARTEMAILING_CONSENT_FIELD',
  defaultValue: '',
);

/// Value posted for [smartEmailingConsentFieldName] when consent is ticked.
const smartEmailingConsentFieldValue = '1';

/// SmartEmailing contact list that should receive Locardo sign-ups.
const smartEmailingContactListName = 'Locardo';
const smartEmailingContactListId = 101;

/// Hidden inputs copied from a typical SmartEmailing HTML snippet.
/// Fill `referrer` / `sessionid` / purpose fields from the real form HTML.
const smartEmailingExtraFields = <String, String>{
  'referrer': '',
  'sessionid': '',
  'sessionUid': '',
};

/// Hidden iframe name used for CORS-safe browser-native form POST.
const smartEmailingIframeName = 'se_hidden_iframe';
