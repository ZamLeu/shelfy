import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// Persists PNG bytes to `<Downloads|Documents>/shelfy/<fileName>`.
///
/// Returns the absolute path written, which the UI reports in its toast.
/// This implementation is only compiled for io platforms (the web build
/// resolves `save_png_web.dart` instead), so `dart:io` is always safe here.
Future<String> savePngPlatform(Uint8List bytes, String fileName) async {
  final Directory baseDir;
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    baseDir = await _desktopBaseDir();
  } else {
    baseDir = await getApplicationDocumentsDirectory();
  }

  final Directory shelfyDir =
      Directory('${baseDir.path}${Platform.pathSeparator}shelfy');
  if (!shelfyDir.existsSync()) {
    shelfyDir.createSync(recursive: true);
  }

  final File file =
      File('${shelfyDir.path}${Platform.pathSeparator}$fileName');
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}

Future<Directory> _desktopBaseDir() async {
  try {
    return await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
  } on UnsupportedError {
    return getApplicationDocumentsDirectory();
  }
}