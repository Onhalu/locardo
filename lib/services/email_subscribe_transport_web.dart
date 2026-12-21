import 'dart:js_interop';

import 'email_subscribe_transport_stub.dart';
import 'smart_emailing_config.dart';

export 'email_subscribe_transport_stub.dart'
    show EmailSubscribeHttpResponse, EmailSubscribeTransport;

@JS('document.createElement')
external JSObject _createElement(JSString tag);

@JS('document.body.appendChild')
external JSObject _appendToBody(JSObject node);

@JS('document.getElementById')
external JSObject? _getElementById(JSString id);

@JS()
@anonymous
extension type _HtmlElement._(JSObject _) implements JSObject {
  external set id(JSString value);
  external set name(JSString value);
  external set method(JSString value);
  external set action(JSString value);
  external set target(JSString value);
  external set type(JSString value);
  external set value(JSString value);
  external set hidden(JSBoolean value);
  external void appendChild(JSObject child);
  external void submit();
  external void remove();
  external CSSStyleDeclaration get style;
}

@JS()
@anonymous
extension type CSSStyleDeclaration._(JSObject _) implements JSObject {
  external set display(String value);
}

/// CORS-safe SmartEmailing submit: a hidden HTML form POSTs into a hidden
/// iframe, the same pattern SmartEmailing's own embed uses. `fetch` to
/// `app.smartemailing.cz` is often blocked by missing CORS headers.
class WebEmailSubscribeTransport implements EmailSubscribeTransport {
  @override
  Future<EmailSubscribeHttpResponse> postForm({
    required Uri uri,
    required Map<String, String> fields,
  }) async {
    _ensureHiddenIframe();
    final form = _createElement('form'.toJS) as _HtmlElement;
    form.method = 'POST'.toJS;
    form.action = uri.toString().toJS;
    form.target = smartEmailingIframeName.toJS;
    form.style.display = 'none';
    for (final entry in fields.entries) {
      final input = _createElement('input'.toJS) as _HtmlElement;
      input.type = 'hidden'.toJS;
      input.name = entry.key.toJS;
      input.value = entry.value.toJS;
      form.appendChild(input);
    }
    _appendToBody(form);
    form.submit();
    form.remove();
    // The iframe navigation is opaque; give the browser a tick to start it.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return const EmailSubscribeHttpResponse(0, 'submitted-via-iframe');
  }

  void _ensureHiddenIframe() {
    if (_getElementById(smartEmailingIframeName.toJS) != null) return;
    final iframe = _createElement('iframe'.toJS) as _HtmlElement;
    iframe.id = smartEmailingIframeName.toJS;
    iframe.name = smartEmailingIframeName.toJS;
    iframe.hidden = true.toJS;
    iframe.style.display = 'none';
    _appendToBody(iframe);
  }
}

EmailSubscribeTransport createEmailSubscribeTransport() =>
    WebEmailSubscribeTransport();
