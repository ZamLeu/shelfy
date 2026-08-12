import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:shelfy/src/models/media_item.dart';
import 'package:shelfy/src/theme/app_colors.dart';

/// A pastel sticker cover that keeps books, movies and games instantly
/// distinguishable while a real cover loads (or when none is attached).
class FallbackCover extends StatelessWidget {
  const FallbackCover({super.key, required this.item, this.iconSize = 26});

  final MediaItem item;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final Color tint = item.category.color;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color.lerp(tint, Colors.white, 0.55)!,
            tint,
          ],
        ),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.ink, width: 1.8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(item.category.emoji, style: TextStyle(fontSize: iconSize + 4)),
          const SizedBox(height: 5),
          Text(
            item.category.label.toUpperCase(),
            style: GoogleFonts.outfit(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// Identity pigment icon per genre.
IconData iconFor(MediaCategory category) => switch (category) {
      MediaCategory.book => Icons.menu_book_outlined,
      MediaCategory.movie => Icons.movie_outlined,
      MediaCategory.game => Icons.sports_esports_outlined,
    };