import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:shelfy/src/theme/app_colors.dart';
import 'package:shelfy/src/ui/widgets/wooden_shelf_bar.dart';

/// The dark wooden shelf frame: "THE VAULT" rail, the shelving [body] slot,
/// and the oak baseline. Shared by the interactive canvas and the export
/// composite so exported art matches the screen.
///
/// The [body] is supplied ready-made — an [Expanded] scrollable for the
/// interactive view, a shrink-wrapped column for the exporter.
class ShelfFrame extends StatelessWidget {
  const ShelfFrame({super.key, required this.pieceCount, required this.body});

  final int pieceCount;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.ink, width: 2.6),
        boxShadow: AppColors.deepShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _VaultRail(pieceCount: pieceCount),
          body,
          const WoodenShelfBar(),
        ],
      ),
    );
  }
}

class _VaultRail extends StatelessWidget {
  const _VaultRail({required this.pieceCount});

  final int pieceCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: const BoxDecoration(
        color: AppColors.lemon,
        border: Border(bottom: BorderSide(color: AppColors.ink, width: 2)),
      ),
      child: Row(
        children: <Widget>[
          Text(
            'THE VAULT',
            style: GoogleFonts.outfit(
              fontSize: 11.5,
              letterSpacing: 4,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const Spacer(),
          Text(
            '$pieceCount ${pieceCount == 1 ? 'PIECE' : 'PIECES'}',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 9.5,
              letterSpacing: 1.5,
              color: AppColors.parchment,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}