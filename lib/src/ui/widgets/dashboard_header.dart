import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:shelfy/src/providers/shelf_provider.dart';
import 'package:shelfy/src/providers/auth_provider.dart';
import 'package:shelfy/src/services/export_service.dart';
import 'package:shelfy/src/theme/app_colors.dart';
import 'package:shelfy/src/ui/screens/auth_screen.dart';
import 'package:shelfy/src/ui/widgets/auth_chip.dart';

/// Top chrome: wordmark, the one-click PNG export, and the Google auth chip.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 0),
      child: Row(
        children: <Widget>[
          const _Wordmark(),
          const Spacer(),
          _exportAction(context),
          const SizedBox(width: 12),
          const AppAuthChip(),
        ],
      ),
    );
  }

  Widget _exportAction(BuildContext context) {
    final AuthProvider auth = context.read<AuthProvider>();
    // Saving a PNG is a guest write action — route to the login prompt.
    final VoidCallback onTap = auth.isGuest
        ? () => showAuthPrompt(context)
        : () => _export(context, ExportMode.fullShelf);
    final VoidCallback onLongPress = auth.isGuest
        ? () => showAuthPrompt(context)
        : () => _showExportMenu(context);

    return Tooltip(
      message: 'Export your shelf (long-press for options)',
      child: InkWell(
        key: const Key('export-button'),
        customBorder: const CircleBorder(),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.lemon,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.ink, width: 2),
          ),
          child: const Icon(
            Icons.ios_share_rounded,
            size: 17,
            color: AppColors.ink,
          ),
        ),
      ),
    );
  }

  Future<void> _export(BuildContext context, ExportMode mode) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final ExportService export = context.read<ExportService>();
    final ShelfProvider shelf = context.read<ShelfProvider>();

    if (mode == ExportMode.fullShelf && shelf.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Add a piece first — nothing to export yet.'),
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _DarkroomDialog(),
    );

    if (!context.mounted) return;

    try {
      final ThemeData theme = Theme.of(context);
      final Uint8List bytes = mode == ExportMode.fullShelf
          ? await export.captureFullShelf(theme: theme, items: shelf.items)
          : await export.captureCurrentView();
      final String destination = await export.save(bytes);
      if (context.mounted) Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text('Shelfy PNG saved — $destination')),
      );
    } catch (e) {
      if (context.mounted) Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text('Export failed — $e')),
      );
    }
  }

  Future<void> _showExportMenu(BuildContext context) async {
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    final RenderBox? overlay =
        Overlay.maybeOf(context)?.context.findRenderObject() as RenderBox?;
    if (box == null || overlay == null) return;

    final Offset anchor = box.localToGlobal(Offset.zero);
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromLTWH(
        anchor.dx + box.size.width - 210,
        anchor.dy + box.size.height + 6,
        210,
        0,
      ),
      Offset.zero & overlay.size,
    );

    final String? choice = await showMenu<String>(
      context: context,
      position: position,
      color: AppColors.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.ink, width: 1.6),
      ),
      items: const <PopupMenuEntry<String>>[
        PopupMenuItem<String>(value: 'full', child: Text('Export full shelf')),
        PopupMenuItem<String>(value: 'view', child: Text('Export current view')),
      ],
    );
    if (choice == null) return;
    if (!context.mounted) return;
    await _export(
      context,
      choice == 'view' ? ExportMode.currentView : ExportMode.fullShelf,
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'SHELFY',
          style: GoogleFonts.bungee(
            fontSize: 19,
            letterSpacing: 1.2,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 5),
        const Row(
          children: <Widget>[
            _WordmarkDot(color: AppColors.violet),
            SizedBox(width: 5),
            _WordmarkDot(color: AppColors.pink),
            SizedBox(width: 5),
            _WordmarkDot(color: AppColors.gilt),
          ],
        ),
      ],
    );
  }
}

class _WordmarkDot extends StatelessWidget {
  const _WordmarkDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.ink, width: 1.4),
      ),
    );
  }
}

class _DarkroomDialog extends StatelessWidget {
  const _DarkroomDialog();

  @override
  Widget build(BuildContext context) {
    return const Dialog(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 28, vertical: 26),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 16),
            Flexible(
              child: Text(
                'Snapping your shelf…',
                style: TextStyle(color: AppColors.ink, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}