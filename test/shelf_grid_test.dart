// Vault grid geometry regression — each grid cell must match the size the
// MediaCard actually renders, so rows never leave dead space under a cover
// (the "gap in the vault").

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:shelfy/src/models/media_item.dart';
import 'package:shelfy/src/ui/widgets/media_card.dart';
import 'package:shelfy/src/ui/widgets/shelf_canvas.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  const double width = 150;

  MediaItem item() => MediaItem(
        id: 'x',
        title: 'Dune',
        category: MediaCategory.book,
        imageUrl: '',
        addedAt: DateTime(2026),
        rating: 4,
      );

  testWidgets('the rendered card fills its grid cell (no vault gap)',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(child: MediaCard(item: item(), width: width)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final double rendered = tester.getSize(find.byType(MediaCard)).height;

    // Exactly what the grid reserves: portrait cover + fixed text block.
    // A few px of slack is invisible, but the old inverted ratio (~160px) or
    // the extra text fudge (~13px) must never come back.
    final double cellHeight =
        width / MediaCover.coverAspect + MediaCard.textBlockHeight;
    expect(rendered, closeTo(cellHeight, 3.0),
        reason: 'card renders $rendered px but the grid cell reserves '
            '$cellHeight px');
  });

  test('ShelfLayout and MediaCard agree on the cell height', () {
    final ShelfLayout layout = ShelfLayout.fromWidth(800);

    // The cell maths must stay locked to the card's real geometry.
    expect(ShelfLayout.coverAspect, MediaCover.coverAspect);
    expect(ShelfLayout.textBlock, MediaCard.textBlockHeight);

    final double cellHeight = layout.cardWidth / ShelfLayout.coverAspect +
        ShelfLayout.textBlock;
    final double cardHeight = layout.cardWidth / MediaCover.coverAspect +
        MediaCard.textBlockHeight;
    expect(cellHeight, cardHeight);
  });
}
