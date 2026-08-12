import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:shelfy/src/auth/user_profile.dart';
import 'package:shelfy/src/providers/auth_provider.dart';
import 'package:shelfy/src/theme/app_colors.dart';
import 'package:shelfy/src/ui/screens/auth_screen.dart';

/// The top-right identity chip.
///
///  * web + configured  → Google's own GIS button (rendered on DOM);
///  * signed in         → avatar with a sign-out menu;
///  * guest preview     → a "PREVIEW" tag with a log-in / leave menu;
///  * everything else   → routes to the auth screen (email + Google).
class AppAuthChip extends StatelessWidget {
  const AppAuthChip({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthProvider auth = context.watch<AuthProvider>();

    if (auth.isBusy) {
      return const Padding(
        padding: EdgeInsets.all(8),
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    if (auth.isSignedIn) {
      return _SignedInChip(profile: auth.profile!);
    }
    if (auth.isGuest) {
      return const _GuestChip();
    }
    // Signed out (and not previewing): the AuthGate already shows AuthScreen,
    // so this only renders in pushed contexts — route there too.
    final Widget? serverButton = auth.buildWebButton();
    if (serverButton != null) return serverButton;
    return _SignInChip(onTap: () => pushAuthScreen(context));
  }
}

/// Preview-mode tag: tapping it offers log-in or leaving preview.
class _GuestChip extends StatelessWidget {
  const _GuestChip();

  Future<void> _showMenu(BuildContext context) async {
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    final RenderBox? overlay =
        Overlay.maybeOf(context)?.context.findRenderObject() as RenderBox?;
    if (box == null || overlay == null) return;

    final Offset anchor = box.localToGlobal(Offset.zero);
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromLTWH(
        anchor.dx - 210,
        anchor.dy + box.size.height + 6,
        230,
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
        PopupMenuItem<String>(
          value: 'login',
          child: Text('Log in or create an account'),
        ),
        PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'leave',
          child: Text('Leave preview mode'),
        ),
      ],
    );

    if (!context.mounted) return;
    switch (choice) {
      case 'login':
        await pushAuthScreen(context);
      case 'leave':
        await context.read<AuthProvider>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: const StadiumBorder(),
      onTap: () => _showMenu(context),
      child: Tooltip(
        message: 'Preview mode \u2014 log in to save pieces',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.canvasLiner,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.ink, width: 2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.visibility_outlined,
                size: 14,
                color: AppColors.parchment,
              ),
              const SizedBox(width: 5),
              Text(
                'PREVIEW',
                style: GoogleFonts.outfit(
                  fontSize: 9.5,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignedInChip extends StatelessWidget {
  const _SignedInChip({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showMenu(context),
      child: Tooltip(
        message: profile.email ?? profile.displayName,
        child: _avatar(profile),
      ),
    );
  }

  Widget _avatar(UserProfile profile) {
    return Container(
      width: 34,
      height: 34,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.canvasLiner,
        border: Border.all(color: AppColors.ink, width: 2),
      ),
      child: profile.photoUrl == null
          ? _monogram(profile)
          : Image.network(
              profile.photoUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _monogram(profile),
            ),
    );
  }

  Widget _monogram(UserProfile profile) {
    return Center(
      child: Text(
        profile.monogram,
        style: GoogleFonts.outfit(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
    );
  }

  Future<void> _showMenu(BuildContext context) async {
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    final RenderBox? overlay =
        Overlay.maybeOf(context)?.context.findRenderObject() as RenderBox?;
    if (box == null || overlay == null) return;

    final Offset anchor = box.localToGlobal(Offset.zero);
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromLTWH(
        anchor.dx - 200,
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
      items: <PopupMenuEntry<String>>[
        PopupMenuItem<String>(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Hello, ${profile.firstName}',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                profile.email ?? 'Private collection',
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  color: AppColors.parchment,
                ),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'signout',
          child: Text(
            'Sign out',
            style: GoogleFonts.outfit(color: AppColors.ink),
          ),
        ),
      ],
    );

    if (choice == 'signout') {
      if (!context.mounted) return;
      await context.read<AuthProvider>().signOut();
      // The chip rebuilds to its signed-out state automatically.
    }
  }
}

class _SignInChip extends StatelessWidget {
  const _SignInChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Tooltip(
        message: 'Sign in with Google',
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.lemon,
            border: Border.all(color: AppColors.ink, width: 2),
          ),
          child: const Icon(
            Icons.person_outline,
            size: 18,
            color: AppColors.violet,
          ),
        ),
      ),
    );
  }
}