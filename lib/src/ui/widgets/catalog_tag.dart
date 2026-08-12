import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:shelfy/src/models/media_item.dart';
import 'package:shelfy/src/theme/app_colors.dart';

/// A stable, deterministic accession number for a piece — survives restarts
/// and reorders without ever showing a changing catalog stamp.
String accessionFor(MediaItem item) {
  final int hash = _fnv1a(item.id);
  return '${item.category.stamp}·${(hash % 100000).toString().padLeft(5, '0')}';
}

int _fnv1a(String value) {
  int hash = 0x811C9DC5;
  for (int i = 0; i < value.length; i++) {
    hash ^= value.codeUnitAt(i);
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}

/// The signature catalog tag, rotated a whisper and pinned to every cover.
class CatalogTag extends StatelessWidget {
  const CatalogTag({super.key, required this.item});

  final MediaItem item;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.02,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.oakLight,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: AppColors.ink, width: 1.5),
          boxShadow: AppColors.stickerShadow,
        ),
        child: Text(
          accessionFor(item),
          style: GoogleFonts.outfit(
            fontSize: 9,
            letterSpacing: 0.8,
            color: AppColors.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}