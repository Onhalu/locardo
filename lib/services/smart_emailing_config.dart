/// Public SmartEmailing v2 webform settings for the Locardo list.
///
/// Values come from the live HTML wrapper for list **Locardo**, ID **101**.
/// No API key belongs here.
library;

/// Public webform POST target. Override with
/// `--dart-define=LOCARDO_SMARTEMAILING_FORM_ACTION=...` if needed.
const smartEmailingFormActionUrl = String.fromEnvironment(
  'LOCARDO_SMARTEMAILING_FORM_ACTION',
  defaultValue:
      'https://app.smartemailing.cz/public/web-forms-v2/display-form/682007-9ofo5miror4oggm929exstvs721ek5g4d3fy9dqw1xrno16mtluwuw1jgfdc11xbgg81ctfojqs2heoisuoy0nqibmk4wjaz0aaq',
);

/// SmartEmailing system e-mail field used by the v2 HTML webform.
const smartEmailingEmailFieldName = 'fields[df_emailaddress]';

/// Optional name field present on the live Locardo form.
const smartEmailingNameFieldName = 'fields[df_name]';

/// Nette form submit signal required by SmartEmailing v2.
const smartEmailingDoFieldName = '_do';
const smartEmailingDoFieldValue = 'webFormHtmlRenderer-webFormForm-submit';

/// Submit button name/value from the live form.
const smartEmailingSubmitFieldName = '_submit';
const smartEmailingSubmitFieldValue = 'PŘIJMI VÝZVU';

/// Optional GDPR / purpose checkbox field. The live Locardo form does not
/// expose a separate purpose checkbox; consent is collected in the game UI.
const smartEmailingConsentFieldName = String.fromEnvironment(
  'LOCARDO_SMARTEMAILING_CONSENT_FIELD',
  defaultValue: '',
);

/// Value posted for [smartEmailingConsentFieldName] when consent is ticked.
const smartEmailingConsentFieldValue = '1';

/// SmartEmailing contact list that should receive Locardo sign-ups.
const smartEmailingContactListName = 'Locardo';
const smartEmailingContactListId = 101;

/// Fallback referrer when the current page URL is unavailable (VM tests).
const smartEmailingReferrerFallback = 'https://locardo.limitlessdreams.cz/';

/// Hidden inputs copied from the live SmartEmailing v2 HTML snippet.
/// `referrer` is filled at submit time with the current page URL.
const smartEmailingExtraFields = <String, String>{
  smartEmailingNameFieldName: '',
  smartEmailingDoFieldName: smartEmailingDoFieldValue,
  smartEmailingSubmitFieldName: smartEmailingSubmitFieldValue,
  'referrer': '',
  'sessionid': '',
  'sessionUid': '',
};

/// Hidden iframe name used for CORS-safe browser-native form POST.
const smartEmailingIframeName = 'se_hidden_iframe';
