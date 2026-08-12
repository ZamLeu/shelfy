import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:shelfy/src/models/media_item.dart';
import 'package:shelfy/src/providers/auth_provider.dart';
import 'package:shelfy/src/providers/shelf_provider.dart';
import 'package:shelfy/src/theme/app_colors.dart';

/// The vault header: a roaming "(Name)'s Vault" (or the offline "My Personal
/// Collection") over chunky emoji badge pills that count the collection.
class GreetingSection extends StatelessWidget {
  const GreetingSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthProvider auth = context.watch<AuthProvider>();
    final ShelfProvider shelf = context.watch<ShelfProvider>();
    final String title = auth.isSignedIn
        ? "${auth.profile!.firstName}'s Vault"
        : 'My Personal Collection';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: GoogleFonts.chewy(fontSize: 26, color: AppColors.ink),
          ),
          const SizedBox(height: 10),
          shelf.isEmpty
              ? const _EmptyRibbon()
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _CountBadge(emoji: '⭐', count: shelf.totalCount),
                    for (final MediaCategory category in MediaCategory.values)
                      _CountBadge(
                        emoji: category.emoji,
                        count: shelf.countFor(category),
                      ),
                  ],
                ),
        ],
      ),
    );
  }
}

/// A chunky happy-yellow ribbon while the shelf is still empty.
class _EmptyRibbon extends StatelessWidget {
  const _EmptyRibbon();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.lemon,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.ink, width: 2),
        boxShadow: AppColors.stickerShadow,
      ),
      child: Text(
        'YOUR CABINET AWAITS ITS FIRST PIECE',
        style: GoogleFonts.outfit(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
          color: AppColors.ink,
        ),
      ),
    );
  }
}

/// A white sticker badge: emoji + count behind a fat ink outline.
class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.emoji, required this.count});

  final String emoji;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.ink, width: 2),
        boxShadow: AppColors.stickerShadow,
      ),
      child: Text(
        '$emoji $count',
        style: GoogleFonts.outfit(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: AppColors.ink,
        ),
      ),
    );
  }
}