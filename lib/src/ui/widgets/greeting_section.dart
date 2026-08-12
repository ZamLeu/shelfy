import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:shelfy/src/models/media_item.dart';
import 'package:shelfy/src/providers/auth_provider.dart';
import 'package:shelfy/src/providers/shelf_provider.dart';
import 'package:shelfy/src/theme/app_colors.dart';

/// The vault header: a roaming "(Name)'s Vault" (or the offline "My Personal
/// Collection") over chunky emoji badge pills that also act as category
/// filters — tap a badge to show only that kind of piece.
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
          shelf.isEmpty && shelf.filter == null
              ? const _EmptyRibbon()
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _FilterBadge(
                      key: const Key('filter-all'),
                      emoji: '⭐',
                      count: shelf.totalCount,
                      accent: AppColors.violet,
                      selected: shelf.filter == null,
                      tooltip: 'Show everything',
                      onTap: () => shelf.setFilter(null),
                    ),
                    for (final MediaCategory category in MediaCategory.values)
                      _FilterBadge(
                        key: Key('filter-${category.stamp.toLowerCase()}'),
                        emoji: category.emoji,
                        count: shelf.countFor(category),
                        accent: category.color,
                        selected: shelf.filter == category,
                        tooltip: 'Show ${category.pluralLabel.toLowerCase()}',
                        onTap: () => shelf.setFilter(
                            shelf.filter == category ? null : category),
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

/// A sticker badge that doubles as a filter toggle: white when idle, filled
/// with the category's pastel and a thicker ink outline when selected.
class _FilterBadge extends StatelessWidget {
  const _FilterBadge({
    super.key,
    required this.emoji,
    required this.count,
    required this.accent,
    required this.selected,
    required this.tooltip,
    required this.onTap,
  });

  final String emoji;
  final int count;
  final Color accent;
  final bool selected;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color fill = Color.lerp(accent, Colors.white, 0.82)!;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? fill : AppColors.canvas,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? accent : AppColors.ink,
              width: selected ? 2.6 : 2,
            ),
            boxShadow: selected ? AppColors.stickerShadow : null,
          ),
          child: Text(
            '$emoji $count',
            style: GoogleFonts.outfit(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}