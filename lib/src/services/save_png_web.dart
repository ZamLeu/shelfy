import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Triggers a browser download of the shelf PNG.
///
/// `dart:html` may see the door, but it's dead-code on modern pipelines:
/// `package:web` + `dart:js_interop` is the supported surface. This file is
/// compiled only by web builds (io builds resolve `save_png_io.dart`).
Future<String> savePngPlatform(Uint8List bytes, String fileName) async {
  final web.Blob blob = web.Blob(
    <JSUint8Array>[bytes.toJS].toJS,
    web.BlobPropertyBag(type: 'image/png'),
  );

  final String url = web.URL.createObjectURL(blob);
  final web.HTMLAnchorElement anchor = web.HTMLAnchorElement()
    ..rel = 'noopener'
    ..href = url
    ..download = fileName
    ..style.display = 'none';

  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);

  return 'Downloaded $fileName';
}