import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:shelfy/src/providers/auth_provider.dart';
import 'package:shelfy/src/providers/shelf_provider.dart';
import 'package:shelfy/src/services/export_service.dart';
import 'package:shelfy/src/theme/app_theme.dart';
import 'package:shelfy/src/ui/screens/home_screen.dart';

/// App root. Providers are constructed by the caller so tests can inject
/// in-memory fakes.
class ShelfyApp extends StatelessWidget {
  const ShelfyApp({
    super.key,
    required this.shelfProvider,
    required this.authProvider,
    required this.exportService,
  });

  final ShelfProvider shelfProvider;
  final AuthProvider authProvider;
  final ExportService exportService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ShelfProvider>.value(value: shelfProvider),
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        Provider<ExportService>.value(value: exportService),
      ],
      child: MaterialApp(
        title: 'Shelfy',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const HomeScreen(),
      ),
    );
  }
}