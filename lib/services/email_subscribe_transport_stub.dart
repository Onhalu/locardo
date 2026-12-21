class EmailSubscribeHttpResponse {
  const EmailSubscribeHttpResponse(this.statusCode, [this.body = '']);

  final int statusCode;
  final String body;
}

abstract class EmailSubscribeTransport {
  Future<EmailSubscribeHttpResponse> postForm({
    required Uri uri,
    required Map<String, String> fields,
  });
}

/// VM / widget-test transport. Real posts happen only in the browser.
class StubEmailSubscribeTransport implements EmailSubscribeTransport {
  @override
  Future<EmailSubscribeHttpResponse> postForm({
    required Uri uri,
    required Map<String, String> fields,
  }) async {
    return const EmailSubscribeHttpResponse(
      0,
      'Subscribe transport is only available in the browser.',
    );
  }
}

EmailSubscribeTransport createEmailSubscribeTransport() =>
    StubEmailSubscribeTransport();
