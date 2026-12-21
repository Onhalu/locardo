import 'package:flutter/services.dart';

class ResultShareOutcome {
  const ResultShareOutcome({
    required this.shared,
    this.copied = false,
    this.cancelled = false,
  });

  final bool shared;
  final bool copied;
  final bool cancelled;
}

/// VM / tests: copy the text payload. Native share is a no-op.
Future<ResultShareOutcome> shareResult({
  required String title,
  required String text,
  required String url,
  Uint8List? pngBytes,
}) async {
  await Clipboard.setData(ClipboardData(text: text));
  return const ResultShareOutcome(shared: false, copied: true);
}

Future<void> downloadResultPng(Uint8List bytes, {String filename = 'locardo-vysledek.png'}) async {}

Future<void> copyResultText(String text) {
  return Clipboard.setData(ClipboardData(text: text));
}

void openShareUrl(String url) {}
