import 'email_subscribe_transport.dart';
import 'smart_emailing_config.dart';
import 'subscribe_referrer.dart';

class EmailSubscribeRequest {
  const EmailSubscribeRequest({
    required this.email,
    required this.consent,
  });

  final String email;
  final bool consent;
}

enum EmailSubscribeStatus { success, notConfigured, invalid, failed }

class EmailSubscribeResult {
  const EmailSubscribeResult(this.status, {this.message});

  final EmailSubscribeStatus status;
  final String? message;

  bool get isSuccess => status == EmailSubscribeStatus.success;
}

/// Public, non-secret subscribe configuration. Defaults to the SmartEmailing
/// webform constants so plugging in the real `action` URL is a 1-line change.
class EmailSubscribeConfig {
  const EmailSubscribeConfig({
    this.formActionUrl = smartEmailingFormActionUrl,
    this.emailFieldName = smartEmailingEmailFieldName,
    this.consentFieldName = smartEmailingConsentFieldName,
    this.consentFieldValue = smartEmailingConsentFieldValue,
    this.extraFields = smartEmailingExtraFields,
  });

  final String formActionUrl;
  final String emailFieldName;
  final String consentFieldName;
  final String consentFieldValue;
  final Map<String, String> extraFields;

  bool get isConfigured => formActionUrl.trim().isNotEmpty;

  Map<String, String> fieldsFor(String email, {String? referrer}) {
    final resolvedReferrer = (referrer ?? currentSubscribeReferrer()).trim();
    final fields = <String, String>{
      ...extraFields,
      emailFieldName: email,
      'referrer': resolvedReferrer.isEmpty
          ? smartEmailingReferrerFallback
          : resolvedReferrer,
    };
    if (consentFieldName.trim().isNotEmpty) {
      fields[consentFieldName] = consentFieldValue;
    }
    return fields;
  }
}

/// Posts a double-opt-in subscribe request to the SmartEmailing webform.
/// UI talks only to this class. Never put API keys in Flutter Web code.
class EmailSubscribeService {
  EmailSubscribeService({
    EmailSubscribeConfig? config,
    EmailSubscribeTransport? transport,
  }) : config = config ?? const EmailSubscribeConfig(),
       _transport = transport ?? createEmailSubscribeTransport();

  final EmailSubscribeConfig config;
  final EmailSubscribeTransport _transport;

  static final _emailPattern = RegExp(
    r'^[A-Z0-9._%+\-]+@[A-Z0-9.\-]+\.[A-Z]{2,}$',
    caseSensitive: false,
  );

  static bool isValidEmail(String email) =>
      _emailPattern.hasMatch(email.trim());

  Future<EmailSubscribeResult> subscribe(EmailSubscribeRequest request) async {
    final email = request.email.trim();
    if (!isValidEmail(email) || !request.consent) {
      return const EmailSubscribeResult(EmailSubscribeStatus.invalid);
    }
    if (!config.isConfigured) {
      return const EmailSubscribeResult(
        EmailSubscribeStatus.notConfigured,
        message: 'SmartEmailing webform action URL is not configured yet.',
      );
    }

    try {
      final response = await _transport.postForm(
        uri: Uri.parse(config.formActionUrl),
        fields: config.fieldsFor(email),
      );
      // Browser-native iframe / no-cors posts cannot read SmartEmailing's
      // response. A completed submit is treated as accepted; double opt-in
      // e-mail is the real confirmation.
      if (response.statusCode == 0 ||
          (response.statusCode >= 200 && response.statusCode < 400)) {
        return const EmailSubscribeResult(EmailSubscribeStatus.success);
      }
      return EmailSubscribeResult(
        EmailSubscribeStatus.failed,
        message: 'HTTP ${response.statusCode}',
      );
    } on Object catch (error) {
      return EmailSubscribeResult(
        EmailSubscribeStatus.failed,
        message: error.toString(),
      );
    }
  }
}
