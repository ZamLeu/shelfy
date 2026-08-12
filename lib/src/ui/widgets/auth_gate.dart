import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:shelfy/src/providers/auth_provider.dart';
import 'package:shelfy/src/ui/screens/auth_screen.dart';
import 'package:shelfy/src/ui/screens/home_screen.dart';

/// Required-entry gate: shows the [AuthScreen] until a session exists (either
/// a signed-in profile or guest preview mode), then swaps to the vault.
/// Watches auth live, so sign-out drops straight back to the login screen.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthProvider auth = context.watch<AuthProvider>();
    if (!auth.isSignedIn && !auth.isGuest) {
      return const AuthScreen();
    }
    return const HomeScreen();
  }
}
