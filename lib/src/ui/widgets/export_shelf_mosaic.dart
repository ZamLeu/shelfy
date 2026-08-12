import 'package:flutter/material.dart';

import 'package:shelfy/src/models/media_item.dart';
import 'package:shelfy/src/ui/widgets/empty_shelf_view.dart';
import 'package:shelfy/src/ui/widgets/media_card.dart';
import 'package:shelfy/src/ui/widgets/shelf_frame.dart';

/// A shrink-wrapped [ShelfFrame] containing **every** shelved piece —
/// the 1-click full-shelf poster. Rendered off-screen by
/// `captureFromLongWidget`, so nothing is clipped by the viewport.
class ExportShelfMosaic extends StatelessWidget {
  const ExportShelfMosaic({super.key, required this.items, required this.width});

  final List<MediaItem> items;
  final double width;

  static const double _cardWidth = 150;
  static const double _gap = 18;
  static const double _padding = 24;

  @override
  Widget build(BuildContext context) {
    final int usableColumns =
        ((width - _padding * 2 + _gap) / (_cardWidth + _gap)).floor();
    final int columns = usableColumns.clamp(1, 12);

    final Widget body = items.isEmpty
        ? const SizedBox(height: 140, child: EmptyShelfView())
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (int i = 0; i < items.length; i += columns) ...<Widget>[
                if (i > 0) const SizedBox(height: 26),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    for (int j = 0; j < columns; j++) ...<Widget>[
                      if (i + j < items.length)
                        Padding(
                          padding: EdgeInsets.only(right: j < columns - 1 ? _gap : 0),
                          child: MediaCard(
                            item: items[i + j],
                            width: _cardWidth,
                          ),
                        ),
                    ],
                  ],
                ),
              ],
              const SizedBox(height: 8),
            ],
          );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: _padding - 8),
      child: ShelfFrame(pieceCount: items.length, body: body),
    );
  }
}