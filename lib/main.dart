import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:shelfy/firebase_options.dart';
import 'package:shelfy/src/data/hive_media_repository.dart';
import 'package:shelfy/src/models/media_item.dart';
import 'package:shelfy/src/providers/auth_provider.dart';
import 'package:shelfy/src/providers/shelf_provider.dart';
import 'package:shelfy/src/services/export_service.dart';
import 'package:shelfy/src/ui/shelfy_app.dart';

/// When enabled, a brand-new (empty) shelf is filled with playful demo pieces
/// on first launch so the vibrant redesigned UI renders with content instantly.
/// Flip to `false` for production builds to keep the shelf pristine.
const bool kSeedDemoShelf = true;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase is optional: on unsupported platforms (e.g. Windows desktop) or
  // when uninitialized the app still boots and degrades to offline preview.
  FirebaseAuth? firebaseAuth;
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    firebaseAuth = FirebaseAuth.instance;
  } catch (e) {
    debugPrint('Shelfy: Firebase unavailable — running offline ($e)');
  }

  await Hive.initFlutter();
  Hive.registerAdapter(MediaItemAdapter());
  final Box<MediaItem> mediaBox = await Hive.openBox<MediaItem>('media');

  if (kSeedDemoShelf && mediaBox.isEmpty) {
    await _seedDemoShelf(mediaBox);
  }

  final ShelfProvider shelf = ShelfProvider(HiveMediaRepository(mediaBox))
    ..start();

  final AuthProvider auth = AuthProvider(firebaseAuth: firebaseAuth);
  unawaited(auth.initialize());

  runApp(
    ShelfyApp(
      shelfProvider: shelf,
      authProvider: auth,
      exportService: ExportService(),
    ),
  );
}

/// Six demo pieces, newest first so the shelf reads top-left.
Future<void> _seedDemoShelf(Box<MediaItem> box) async {
  final DateTime now = DateTime.now();
  final List<MediaItem> demo = <MediaItem>[
    MediaItem(
      id: 'demo-spirited-away',
      title: 'Spirited Away',
      category: MediaCategory.movie,
      imageUrl: '',
      rating: 5.0,
      addedAt: now.subtract(const Duration(days: 2)),
      notes: 'The bathhouse forever. No-Face is the best character.',
    ),
    MediaItem(
      id: 'demo-dune',
      title: 'Dune',
      category: MediaCategory.book,
      imageUrl: '',
      rating: 4.5,
      addedAt: now.subtract(const Duration(days: 5)),
      notes: 'The spice must flow. — Maybe read Messiah next.',
    ),
    MediaItem(
      id: 'demo-stardew',
      title: 'Stardew Valley',
      category: MediaCategory.game,
      imageUrl: '',
      rating: 4.5,
      addedAt: now.subtract(const Duration(days: 9)),
      notes: 'Year 2 farm save is thriving.',
    ),
    MediaItem(
      id: 'demo-barbie',
      title: 'Barbie',
      category: MediaCategory.movie,
      imageUrl: '',
      rating: 4.0,
      addedAt: now.subtract(const Duration(days: 13)),
    ),
    MediaItem(
      id: 'demo-atomic-habits',
      title: 'Atomic Habits',
      category: MediaCategory.book,
      imageUrl: '',
      rating: 3.5,
      addedAt: now.subtract(const Duration(days: 18)),
      notes: '1% better every single day.',
    ),
    MediaItem(
      id: 'demo-mariokart',
      title: 'Mario Kart 8 Deluxe',
      category: MediaCategory.game,
      imageUrl: '',
      rating: 5.0,
      addedAt: now.subtract(const Duration(days: 24)),
      notes: 'Blue-shell karma is real.',
    ),
  ];
  for (final MediaItem item in demo) {
    await box.add(item);
  }
}
