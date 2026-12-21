import 'dart:js_interop';

import 'package:flutter/services.dart';

import 'open_link.dart';
import 'result_share_stub.dart';

export 'result_share_stub.dart' show ResultShareOutcome;

@JS('navigator.share')
external JSPromise<JSAny?>? _share(JSObject data);

@JS('navigator.canShare')
external JSBoolean? _canShare(JSObject data);

@JS('navigator.clipboard.writeText')
external JSPromise<JSAny?>? _writeText(JSString text);

@JS('Uint8Array')
extension type _JSUint8Array._(JSObject _) implements JSObject {
  external factory _JSUint8Array(JSArrayBuffer buffer);
}

@JS('Blob')
extension type _Blob._(JSObject _) implements JSObject {
  external factory _Blob(JSArray<JSAny?> parts, JSObject options);
}

@JS('File')
extension type _File._(JSObject _) implements JSObject {
  external factory _File(
    JSArray<JSAny?> parts,
    JSString name,
    JSObject options,
  );
}

@JS('URL.createObjectURL')
external JSString _createObjectUrl(JSObject blob);

@JS('URL.revokeObjectURL')
external void _revokeObjectUrl(JSString url);

@JS('document.createElement')
external JSObject _createElement(JSString tag);

@JS()
@anonymous
extension type _Anchor._(JSObject _) implements JSObject {
  external set href(JSString value);
  external set download(JSString value);
  external void click();
}

@JS()
@anonymous
extension type _ShareData._(JSObject _) implements JSObject {
  external factory _ShareData({
    JSString? title,
    JSString? text,
    JSString? url,
    JSArray<JSAny?>? files,
  });
}

@JS()
@anonymous
extension type _BlobOptions._(JSObject _) implements JSObject {
  external factory _BlobOptions({JSString type});
}

bool _canShareFiles(_File file) {
  try {
    final data = _ShareData(files: <JSAny?>[file].toJS);
    return _canShare(data)?.toDart ?? false;
  } on Object {
    return false;
  }
}

_File _pngFile(Uint8List bytes) {
  final buffer = bytes.buffer.toJS;
  final array = _JSUint8Array(buffer);
  return _File(
    <JSAny?>[array].toJS,
    'locardo-vysledek.png'.toJS,
    _BlobOptions(type: 'image/png'.toJS),
  );
}

Future<ResultShareOutcome> shareResult({
  required String title,
  required String text,
  required String url,
  Uint8List? pngBytes,
}) async {
  try {
    if (pngBytes != null) {
      final file = _pngFile(pngBytes);
      if (_canShareFiles(file)) {
        final pending = _share(
          _ShareData(
            title: title.toJS,
            text: text.toJS,
            files: <JSAny?>[file].toJS,
          ),
        );
        if (pending != null) {
          await pending.toDart;
          return const ResultShareOutcome(shared: true);
        }
      }
    }
    final pending = _share(
      _ShareData(title: title.toJS, text: text.toJS, url: url.toJS),
    );
    if (pending != null) {
      await pending.toDart;
      return const ResultShareOutcome(shared: true);
    }
  } on Object catch (error) {
    final message = error.toString();
    if (message.contains('AbortError') || message.contains('Abort')) {
      return const ResultShareOutcome(shared: false, cancelled: true);
    }
  }

  try {
    await copyResultText(text);
    return const ResultShareOutcome(shared: false, copied: true);
  } on Object {
    await Clipboard.setData(ClipboardData(text: text));
    return const ResultShareOutcome(shared: false, copied: true);
  }
}

Future<void> downloadResultPng(
  Uint8List bytes, {
  String filename = 'locardo-vysledek.png',
}) async {
  final blob = _Blob(
    <JSAny?>[_JSUint8Array(bytes.buffer.toJS)].toJS,
    _BlobOptions(type: 'image/png'.toJS),
  );
  final objectUrl = _createObjectUrl(blob);
  final anchor = _createElement('a'.toJS) as _Anchor;
  anchor.href = objectUrl;
  anchor.download = filename.toJS;
  anchor.click();
  _revokeObjectUrl(objectUrl);
}

Future<void> copyResultText(String text) async {
  try {
    final pending = _writeText(text.toJS);
    if (pending != null) {
      await pending.toDart;
      return;
    }
  } on Object {
    // Fall through to Flutter's clipboard channel.
  }
  await Clipboard.setData(ClipboardData(text: text));
}

void openShareUrl(String url) => openExternalLink(url);
