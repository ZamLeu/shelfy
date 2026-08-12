import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:screenshot/screenshot.dart';

import 'package:shelfy/src/models/media_item.dart';
import 'package:shelfy/src/services/save_png.dart';
import 'package:shelfy/src/ui/widgets/export_shelf_mosaic.dart';

enum ExportMode { fullShelf, currentView }

/// Captures and persists HD PNG exports of the shelf.
///
/// * [captureCurrentView] — pixel-snaps the visible canvas (3x upscale,
///   2160px-wide shells at a typical desktop width).
/// * [captureFullShelf]   — re-renders *every* item into a single poster via
///   [ScreenshotController.captureFromLongWidget], so tall collections are
///   never clipped by the viewport.
class ExportService {
  ExportService();

  final ScreenshotController controller = ScreenshotController();

  /// The visible shelf canvas; must be mounted (it always is on HomeScreen).
  Future<Uint8List> captureCurrentView({double pixelRatio = 3.0}) async {
    final Uint8List? bytes = await controller.capture(
      delay: const Duration(milliseconds: 80),
      pixelRatio: pixelRatio,
    );
    if (bytes == null) {
      throw StateError('The shelf canvas is not mounted yet.');
    }
    return bytes;
  }

  /// Full-shelf poster — every piece, no scrolling.
  ///
  /// Takes the app [ThemeData] (captured synchronously by the caller) so the
  /// out-of-tree composite renders with the same typographic identity without
  /// threading a `BuildContext` across async gaps.
  Future<Uint8List> captureFullShelf({
    required ThemeData theme,
    required List<MediaItem> items,
  }) async {
    const double width = 900;
    final Widget mosaic = ExportShelfMosaic(items: items, width: width);
    return controller.captureFromLongWidget(
      Theme(
        data: theme,
        child: Material(type: MaterialType.transparency, child: mosaic),
      ),
      delay: const Duration(milliseconds: 250),
      pixelRatio: 3.0,
      constraints: const BoxConstraints(maxWidth: width),
    );
  }

  /// Persists the capture through the platform saver; returns the human
  /// readable destination for the confirmation toast.
  Future<String> save(Uint8List bytes) {
    final String stamp =
        DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    return savePngBytes(bytes, fileName: 'shelfy_$stamp.png');
  }
}