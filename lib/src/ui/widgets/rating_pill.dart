import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:shelfy/src/theme/app_colors.dart';

/// A sticker-star rating seal pinned to covers and the detail sheet.
class RatingPill extends StatelessWidget {
  const RatingPill({super.key, required this.rating, this.compact = false});

  final double rating;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final double fontSize = compact ? 10 : 11.5;
    final double iconSize = compact ? 11 : 14;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 9, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.lemon,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppColors.ink, width: 1.6),
        boxShadow: AppColors.stickerShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.star_rounded, size: iconSize, color: AppColors.violet),
          const SizedBox(width: 4),
          Text(
            rating.toStringAsFixed(1),
            style: GoogleFonts.outfit(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}