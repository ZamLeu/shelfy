import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:shelfy/src/models/media_item.dart';
import 'package:shelfy/src/providers/auth_provider.dart';
import 'package:shelfy/src/providers/shelf_provider.dart';
import 'package:shelfy/src/theme/app_colors.dart';
import 'package:shelfy/src/ui/screens/auth_screen.dart';
import 'package:shelfy/src/ui/widgets/add_media_dialog.dart';
import 'package:shelfy/src/ui/widgets/catalog_tag.dart';
import 'package:shelfy/src/ui/widgets/media_card.dart';
import 'package:shelfy/src/ui/widgets/rating_pill.dart';

/// Bottom-sheet catalog reading for one piece.
Future<void> showMediaDetails(BuildContext context, MediaItem item) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => MediaDetailsSheet(item: item),
  );
}

/// Shared remove confirmation (long-press on a card, or the detail sheet).
Future<void> confirmRemove(BuildContext context, MediaItem item) async {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) => AlertDialog(
      title: Text('Remove "${item.title}"?'),
      content: const Text(
        'This piece leaves your shelf. Covers stay wherever they live.',
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Keep it'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Remove'),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  if (!context.mounted) return;

  await context.read<ShelfProvider>().removeItem(item.id);
  messenger.showSnackBar(
    const SnackBar(content: Text('Removed from the shelf.')),
  );
}

class MediaDetailsSheet extends StatelessWidget {
  const MediaDetailsSheet({super.key, required this.item});

  final MediaItem item;

  /// Guests can browse but not edit/remove — any write tap opens the prompt.
  VoidCallback _guestActions(BuildContext context, VoidCallback action) {
    final AuthProvider auth = context.read<AuthProvider>();
    if (auth.isGuest) {
      return () => showAuthPrompt(context);
    }
    return action;
  }

  @override
  Widget build(BuildContext context) {
    final ShelfProvider shelf = context.watch<ShelfProvider>();
    final MediaItem current = shelf.itemById(item.id) ?? item;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'SHELFY · CATALOGUE ENTRY',
            style: GoogleFonts.outfit(
              fontSize: 10,
              letterSpacing: 2.5,
              fontWeight: FontWeight.w700,
              color: AppColors.violet,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              MediaCover(item: current, width: 128),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: current.category.pastel,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.ink,
                              width: 1.4,
                            ),
                          ),
                          child: Text(
                            current.category.label.toUpperCase(),
                            style: GoogleFonts.outfit(
                              fontSize: 9.5,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        const Spacer(),
                        RatingPill(rating: current.rating, compact: true),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      current.title,
                      style: GoogleFonts.chewy(
                        fontSize: 21,
                        height: 1.2,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      accessionFor(current),
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10.5,
                        letterSpacing: 0.6,
                        color: AppColors.parchment,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Added ${DateFormat('MMMM d, yyyy').format(current.addedAt)}',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10.5,
                        letterSpacing: 0.6,
                        color: AppColors.parchment.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (current.notes != null && current.notes!.isNotEmpty) ...<Widget>[
            const SizedBox(height: 24),
            const Divider(color: AppColors.line),
            const SizedBox(height: 14),
            Text(
              'NOTES',
              style: GoogleFonts.outfit(
                fontSize: 10,
                letterSpacing: 2,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              current.notes!,
              style: GoogleFonts.outfit(
                fontSize: 13.5,
                height: 1.5,
                color: AppColors.parchment,
              ),
            ),
          ],
          const SizedBox(height: 26),
          Row(
            children: <Widget>[
              OutlinedButton.icon(
                onPressed: _guestActions(context, () {
                  AddMediaDialog.showEdit(context, current);
                }),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Edit'),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed:
                    _guestActions(context, () => confirmRemove(context, current)),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Remove'),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}