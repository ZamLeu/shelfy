import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:shelfy/src/providers/auth_provider.dart';
import 'package:shelfy/src/ui/screens/auth_screen.dart';
import 'package:shelfy/src/ui/widgets/add_media_dialog.dart';
import 'package:shelfy/src/ui/widgets/dashboard_header.dart';
import 'package:shelfy/src/ui/widgets/greeting_section.dart';
import 'package:shelfy/src/ui/widgets/shelf_canvas.dart';

/// Single-screen vault: header, greeting, and the full-width [ShelfCanvas].
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        key: const Key('fab-add'),
        tooltip: 'Reserve a piece',
        onPressed: () {
          final AuthProvider auth = context.read<AuthProvider>();
          if (auth.isGuest) {
            showAuthPrompt(context);
          } else {
            AddMediaDialog.show(context);
          }
        },
        child: const Icon(Icons.add, size: 26),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const DashboardHeader(),
            const GreetingSection(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: const ShelfCanvas(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}