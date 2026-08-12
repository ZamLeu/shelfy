import 'dart:typed_data';

import 'save_png_io.dart' if (dart.library.js_interop) 'save_png_web.dart';

/// Platform dispatcher for HD PNG persistence.
///
/// * web  → browser download via a Blob + anchor click;
/// * io   → a `shelfy/` folder under Downloads (desktop) or Documents (mobile).
Future<String> savePngBytes(Uint8List bytes, {required String fileName}) =>
    savePngPlatform(bytes, fileName);