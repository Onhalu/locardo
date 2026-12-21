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
  test('SmartEmailing v2 action URL and list metadata are configured', () {
    expect(smartEmailingFormActionUrl, isNotEmpty);
    expect(
      smartEmailingFormActionUrl,
      'https://app.smartemailing.cz/public/web-forms-v2/display-form/682007-9ofo5miror4oggm929exstvs721ek5g4d3fy9dqw1xrno16mtluwuw1jgfdc11xbgg81ctfojqs2heoisuoy0nqibmk4wjaz0aaq',
    );
    expect(smartEmailingContactListId, 101);
    expect(smartEmailingContactListName, 'Locardo');
    expect(smartEmailingEmailFieldName, 'fields[df_emailaddress]');
    expect(smartEmailingDoFieldValue, 'webFormHtmlRenderer-webFormForm-submit');
    expect(smartEmailingSubmitFieldValue, 'PŘIJMI VÝZVU');
  });

  test('rejects invalid email and missing consent', () async {
    final service = EmailSubscribeService(
      config: const EmailSubscribeConfig(),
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

  test('posts the live SmartEmailing v2 webform fields', () async {
    final transport = _FakeTransport(0);
    final service = EmailSubscribeService(
      config: const EmailSubscribeConfig(),
      transport: transport,
    );
    final result = await service.subscribe(
      const EmailSubscribeRequest(email: ' hrac@example.cz ', consent: true),
    );
    expect(result.isSuccess, isTrue);
    expect(transport.uri.toString(), smartEmailingFormActionUrl);
    expect(transport.fields?[smartEmailingEmailFieldName], 'hrac@example.cz');
    expect(transport.fields?[smartEmailingNameFieldName], '');
    expect(transport.fields?[smartEmailingDoFieldName], smartEmailingDoFieldValue);
    expect(
      transport.fields?[smartEmailingSubmitFieldName],
      smartEmailingSubmitFieldValue,
    );
    expect(transport.fields?['referrer'], smartEmailingReferrerFallback);
    expect(transport.fields?['sessionid'], '');
    expect(transport.fields?['sessionUid'], '');
  });
}
