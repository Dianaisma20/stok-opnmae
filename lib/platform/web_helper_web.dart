import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

void simpanLokal(String key, String value) =>
    web.window.localStorage.setItem(key, value);
String? bacaLokal(String key) => web.window.localStorage.getItem(key);
void hapusLokal(String key) => web.window.localStorage.removeItem(key);
void tulisCookieMentah(String cookie) => web.document.cookie = cookie;
String semuaCookie() => web.document.cookie;

void unduhFile(List<int> bytes, String fileName, String mimeType) {
  final blob = web.Blob(
    [Uint8List.fromList(bytes).toJS].toJS,
    web.BlobPropertyBag(type: mimeType),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.document.createElement('a') as web.HTMLAnchorElement
    ..href = url
    ..download = fileName;
  web.document.body?.appendChild(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
}
