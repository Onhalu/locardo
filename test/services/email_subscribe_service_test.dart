import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/services/email_subscribe_service.dart';
import 'package:locardo/services/email_subscribe_transport_stub.dart';
import 'package:locardo/services/smart_emailing_config.dart';

class _FakeTransport implements EmailSubscribeTransport {
  _FakeTransport(this.statusCode);

  final int statusCode;
  Uri? uri;
  Map<String, String>? fields;

  @override
  Future<EmailSubscribeHttpResponse> postForm({
    required Uri uri,
    required Map<String, String> fields,
  }) async {
    this.uri = uri;
    this.fields = fields;
    return EmailSubscribeHttpResponse(statusCode);
  }
}

void main() {
  test('rejects invalid email and missing consent', () async {
    final service = EmailSubscribeService(
      config: const EmailSubscribeConfig(
        formActionUrl: 'https://app.smartemailing.cz/public/web-forms/form',
      ),
      transport: _FakeTransport(200),
    );
    expect(
      (await service.subscribe(
        const EmailSubscribeRequest(email: 'not-an-email', consent: true),
      )).status,
      EmailSubscribeStatus.invalid,
    );
    expect(
      (await service.subscribe(
        const EmailSubscribeRequest(email: 'hrac@example.cz', consent: false),
      )).status,
      EmailSubscribeStatus.invalid,
    );
  });

  test('returns notConfigured when the webform action URL is empty', () async {
    final service = EmailSubscribeService(
      config: const EmailSubscribeConfig(formActionUrl: ''),
      transport: _FakeTransport(200),
    );
    final result = await service.subscribe(
      const EmailSubscribeRequest(email: 'hrac@example.cz', consent: true),
    );
    expect(result.status, EmailSubscribeStatus.notConfigured);
  });

  test('posts SmartEmailing webform fields including extras', () async {
    final transport = _FakeTransport(0);
    final service = EmailSubscribeService(
      config: const EmailSubscribeConfig(
        formActionUrl:
            'https://app.smartemailing.cz/public/web-forms/subscribe/locardo',
        consentFieldName: 'fields[purpose_gdpr]',
        extraFields: {'referrer': '', 'sessionid': 'abc'},
      ),
      transport: transport,
    );
    final result = await service.subscribe(
      const EmailSubscribeRequest(email: ' hrac@example.cz ', consent: true),
    );
    expect(result.isSuccess, isTrue);
    expect(
      transport.uri.toString(),
      'https://app.smartemailing.cz/public/web-forms/subscribe/locardo',
    );
    expect(transport.fields?[smartEmailingEmailFieldName], 'hrac@example.cz');
    expect(transport.fields?['fields[purpose_gdpr]'], '1');
    expect(transport.fields?['sessionid'], 'abc');
    expect(smartEmailingContactListId, 101);
    expect(smartEmailingContactListName, 'Locardo');
  });
}
