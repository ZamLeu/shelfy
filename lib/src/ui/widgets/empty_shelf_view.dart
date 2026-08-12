import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:shelfy/src/theme/app_colors.dart';

/// Friendly sticker callout shown while no pieces are shelved (or a filter
/// matches nothing). Copy is overridable for the filtered-empty state.
class EmptyShelfView extends StatelessWidget {
  const EmptyShelfView({super.key, this.title, this.message});

  final String? title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 68,
            height: 68,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.lemon,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.ink, width: 2),
              boxShadow: AppColors.stickerShadow,
            ),
            child: const Text('📚', style: TextStyle(fontSize: 32)),
          ),
          const SizedBox(height: 16),
          Text(
            title ?? 'The shelf is empty.',
            style: GoogleFonts.chewy(fontSize: 24, color: AppColors.ink),
          ),
          const SizedBox(height: 6),
          Text(
            message ?? 'Press + to reserve the first piece.',
            style: GoogleFonts.outfit(
              fontSize: 13,
              color: AppColors.parchment,
            ),
          ),
        ],
      ),
    );
  }
}