import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:shelfy/src/models/media_item.dart';
import 'package:shelfy/src/theme/app_colors.dart';
import 'package:shelfy/src/ui/widgets/catalog_tag.dart';
import 'package:shelfy/src/ui/widgets/fallback_cover.dart';
import 'package:shelfy/src/ui/widgets/rating_pill.dart';

/// A 2 : 3.25 book-cloth cover (width : height). Used by the grid, the export
/// composite, and the detail sheet; width drives every interior ratio.
class MediaCover extends StatelessWidget {
  const MediaCover({
    super.key,
    required this.item,
    required this.width,
    this.radius = 10,
  });

  /// Cover proportion — a portrait book, height = width / 0.62. Shared with
  /// the grid cell maths ([ShelfLayout]) so cells never leave dead space.
  static const double coverAspect = 2 / 3.25;

  final MediaItem item;
  final double width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: AspectRatio(
        aspectRatio: coverAspect,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x2E121214),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: _cover(),
              ),
            ),
            Positioned(top: 6, left: 6, child: RatingPill(rating: item.rating)),
            Positioned(top: 6, right: 6, child: CatalogTag(item: item)),
          ],
        ),
      ),
    );
  }

  Widget _cover() {
    if (item.hasLocalCover) {
      return Image.memory(
        item.coverBytes!,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => FallbackCover(item: item),
      );
    }
    return item.imageUrl.isEmpty
        ? FallbackCover(item: item)
        : Image.network(
            item.imageUrl,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => FallbackCover(item: item),
            loadingBuilder: (context, child, progress) =>
                progress == null ? child : FallbackCover(item: item),
          );
  }
}

/// One cell of the shelf grid. Text zones are fixed-height so cells stay
/// perfectly rectangular regardless of title length.
class MediaCard extends StatelessWidget {
  const MediaCard({
    super.key,
    required this.item,
    required this.width,
    this.onTap,
    this.onLongPress,
  });

  final MediaItem item;
  final double width;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Fixed text block height below the cover (title 2 lines + meta line).
  static const double textBlockHeight = 60;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: item.title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onLongPress: onLongPress,
        child: SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              MediaCover(item: item, width: width),
              const SizedBox(height: 8),
              SizedBox(
                height: 32,
                child: Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.outfit(
                    fontSize: 12.5,
                    height: 1.28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${item.category.label} · ${DateFormat('yyyy').format(item.addedAt)}',
                style: GoogleFonts.outfit(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.parchment,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}