import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';

import 'package:shelfy/src/models/media_item.dart';
import 'package:shelfy/src/providers/auth_provider.dart';
import 'package:shelfy/src/providers/shelf_provider.dart';
import 'package:shelfy/src/services/export_service.dart';
import 'package:shelfy/src/ui/screens/auth_screen.dart';
import 'package:shelfy/src/ui/widgets/empty_shelf_view.dart';
import 'package:shelfy/src/ui/widgets/media_card.dart';
import 'package:shelfy/src/ui/widgets/media_details_sheet.dart';
import 'package:shelfy/src/ui/widgets/shelf_frame.dart';

/// Compact desktop grid metrics for the shelving.
const double kMaxCardWidth = 170;
const double kGridGap = 12;
const double kGridPadding = 16;
const double kGridRowGap = 14;

/// The main canvas. A `Screenshot` + `RepaintBoundary` around the live
/// [ShelfFrame] powers the "current view" HD export.
class ShelfCanvas extends StatelessWidget {
  const ShelfCanvas({super.key});

  @override
  Widget build(BuildContext context) {
    final ExportService export = context.read<ExportService>();
    final ShelfProvider shelf = context.watch<ShelfProvider>();

    return Screenshot(
      controller: export.controller,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double available =
              constraints.maxWidth.isFinite ? constraints.maxWidth : 0;
          final List<MediaItem> visible = shelf.visibleItems;
          final ShelfLayout layout = ShelfLayout.fromWidth(
            available,
            itemCount: shelf.isFiltered ? -1 : visible.length,
          );
          final Widget body = visible.isEmpty
              ? Expanded(
                  child: shelf.isFiltered
                      ? EmptyShelfView(
                          title:
                              'No ${shelf.filter!.pluralLabel.toLowerCase()} on this shelf yet',
                          message:
                              'Tap the ${shelf.filter!.emoji} badge again to see everything.',
                        )
                      : const EmptyShelfView(),
                )
              : Expanded(
                  child: Scrollbar(
                    thumbVisibility: false,
                    child: CustomScrollView(
                      key: const Key('shelf-grid'),
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      slivers: <Widget>[
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: kGridPadding,
                            vertical: 18,
                          ),
                          sliver: SliverGrid(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: layout.columns,
                              mainAxisSpacing: kGridRowGap,
                              crossAxisSpacing: kGridGap,
                              childAspectRatio: layout.cardAspectRatio,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (BuildContext _, int index) {
                                final item = visible[index];
                                return MediaCard(
                                  item: item,
                                  width: layout.cardWidth,
                                  onTap: _openDetails(context, item),
                                  onLongPress: _confirmRemove(context, item),
                                );
                              },
                              childCount: visible.length,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
          return ShelfFrame(pieceCount: visible.length, body: body);
        },
      ),
    );
  }

  VoidCallback _openDetails(BuildContext context, MediaItem item) =>
      () => showMediaDetails(context, item);

  /// Long-press remove is a write action: guests get the log-in prompt instead.
  VoidCallback _confirmRemove(BuildContext context, MediaItem item) => () {
        if (context.read<AuthProvider>().isGuest) {
          showAuthPrompt(context);
        } else {
          confirmRemove(context, item);
        }
      };
}

/// Responsive grid maths: fixed cover proportions, exact per-column cells.
class ShelfLayout {
  const ShelfLayout({required this.columns, required this.cardWidth});

  final int columns;
  final double cardWidth;

  /// The text block below each cover (title 2 lines + meta line) — must match
  /// the real [MediaCard] height so grid cells leave no dead space.
  static const double textBlock = MediaCard.textBlockHeight;

  /// The cover occupies a 2 : 3.25 (width : height) book box.
  static const double coverAspect = MediaCover.coverAspect;

  double get cardHeight => cardWidth / coverAspect + textBlock;

  double get cardAspectRatio => cardWidth / cardHeight;

  /// Columns limited by the *frame interior* (ceil'd so cells never exceed
  /// [kMaxCardWidth]), then never exceed the shelved piece count so sparse
  /// shelves fill the row edge-to-edge instead of leaving a wide white slot.
  /// Pass a negative [itemCount] to skip the count cap (filtered views).
  static ShelfLayout fromWidth(double width, {int itemCount = -1}) {
    int columns = ((width - kGridPadding * 2 + kGridGap) / (kMaxCardWidth + kGridGap))
        .floor();
    if (columns < 1) columns = 1;
    if (itemCount >= 0 && columns > itemCount) {
      columns = itemCount < 1 ? 1 : itemCount;
    }
    final double cardWidth =
        (width - kGridPadding * 2 - kGridGap * (columns - 1)) / columns;
    return ShelfLayout(columns: columns, cardWidth: cardWidth);
  }
}