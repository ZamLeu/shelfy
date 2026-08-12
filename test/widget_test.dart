// Shelfy widget tests — the auth gate, guest preview mode, and the vault grid.
// Uses an in-memory repository so the suite runs without Hive or plugins.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:shelfy/src/auth/user_profile.dart';
import 'package:shelfy/src/data/media_repository.dart';
import 'package:shelfy/src/models/media_item.dart';
import 'package:shelfy/src/providers/auth_provider.dart';
import 'package:shelfy/src/providers/shelf_provider.dart';
import 'package:shelfy/src/services/export_service.dart';
import 'package:shelfy/src/ui/shelfy_app.dart';
import 'package:shelfy/src/ui/widgets/star_rating_input.dart';

void main() {
  setUp(() {
    // Fonts are fetched at runtime in release; tests stay offline and use the
    // built-in fallbacks so no HTTP or pending timers leak into the suite.
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  ShelfProvider freshShelf() =>
      ShelfProvider(_MemoryMediaRepository())..start();

  AuthProvider signedIn() {
    final AuthProvider auth = AuthProvider();
    auth.setProfileForTesting(
      const UserProfile(displayName: 'Azam', email: 'azam@example.com'),
    );
    return auth;
  }

  AuthProvider guest() {
    final AuthProvider auth = AuthProvider();
    auth.continueAsGuest();
    return auth;
  }

  Widget buildApp({required AuthProvider auth, required ShelfProvider shelf}) {
    return ShelfyApp(
      shelfProvider: shelf,
      authProvider: auth,
      exportService: ExportService(),
    );
  }

  testWidgets('boots to the auth screen when signed out',
      (WidgetTester tester) async {
    final ShelfProvider shelf = freshShelf();
    await tester.pumpWidget(buildApp(auth: AuthProvider(), shelf: shelf));
    await tester.pumpAndSettle();

    expect(find.text('SHELFY'), findsOneWidget);
    expect(find.text('Welcome back to your vault'), findsOneWidget);
    expect(find.text('LOG IN'), findsOneWidget);
    expect(find.text('SIGN UP'), findsOneWidget);
    expect(find.text('Continue as guest'), findsOneWidget);
    expect(find.byKey(const Key('auth-submit')), findsOneWidget);
  });

  testWidgets('guest entry opens the vault in preview mode',
      (WidgetTester tester) async {
    final ShelfProvider shelf = freshShelf();
    await tester.pumpWidget(buildApp(auth: AuthProvider(), shelf: shelf));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('auth-guest')));
    await tester.tap(find.byKey(const Key('auth-guest')));
    await tester.pumpAndSettle();

    expect(find.text('My Personal Collection'), findsOneWidget);
    expect(find.text('The shelf is empty.'), findsOneWidget);
    expect(find.text('PREVIEW'), findsOneWidget);
  });

  testWidgets('guests get a log-in prompt instead of the add dialog',
      (WidgetTester tester) async {
    final ShelfProvider shelf = freshShelf();
    await tester.pumpWidget(buildApp(auth: guest(), shelf: shelf));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('fab-add')));
    await tester.pumpAndSettle();

    expect(find.text('Save pieces to your shelf'), findsOneWidget);
    expect(find.text('Log in or create an account'), findsOneWidget);
    expect(find.text('Add to your shelf'), findsNothing);
  });

  testWidgets('signed-in users see their vault greeting',
      (WidgetTester tester) async {
    final ShelfProvider shelf = freshShelf();
    await tester.pumpWidget(buildApp(auth: signedIn(), shelf: shelf));
    await tester.pumpAndSettle();

    expect(find.text("Azam's Vault"), findsOneWidget);
    expect(find.text('The shelf is empty.'), findsOneWidget);
  });

  testWidgets('shelving an item renders a card and updates the count badges',
      (WidgetTester tester) async {
    final ShelfProvider shelf = freshShelf();
    await tester.pumpWidget(buildApp(auth: signedIn(), shelf: shelf));
    await tester.pumpAndSettle();

    final MediaItem? added = await shelf.addItem(
      title: 'Dune',
      category: MediaCategory.book,
      rating: 4.5,
    );
    expect(added, isNotNull);
    await tester.pumpAndSettle();

    expect(find.text('Dune'), findsOneWidget);
    expect(find.text('⭐ 1'), findsOneWidget);
    expect(find.text('📚 1'), findsOneWidget);
    expect(find.text('🎬 0'), findsOneWidget);
    expect(find.text('🎮 0'), findsOneWidget);
    expect(find.text('The shelf is empty.'), findsNothing);
  });

  testWidgets('the floating action button opens the add dialog',
      (WidgetTester tester) async {
    final ShelfProvider shelf = freshShelf();
    await tester.pumpWidget(buildApp(auth: signedIn(), shelf: shelf));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('fab-add')));
    await tester.pumpAndSettle();

    expect(find.text('Add to your shelf'), findsNWidgets(2)); // title + CTA
    expect(find.text('Reserve a piece of your collection.'), findsOneWidget);
    expect(find.byKey(const Key('add-submit')), findsOneWidget);
  });

  testWidgets('category badges filter the grid',
      (WidgetTester tester) async {
    final ShelfProvider shelf = freshShelf();
    await tester.pumpWidget(buildApp(auth: signedIn(), shelf: shelf));
    await tester.pumpAndSettle();

    await shelf.addItem(
        title: 'Dune', category: MediaCategory.book, rating: 4.5);
    await shelf.addItem(
        title: 'Inception', category: MediaCategory.movie, rating: 5.0);
    await tester.pumpAndSettle();

    expect(find.text('⭐ 2'), findsOneWidget);
    expect(find.text('Dune'), findsOneWidget);
    expect(find.text('Inception'), findsOneWidget);

    await tester.tap(find.byKey(const Key('filter-b')));
    await tester.pumpAndSettle();

    expect(find.text('Dune'), findsOneWidget);
    expect(find.text('Inception'), findsNothing);

    await tester.tap(find.byKey(const Key('filter-b')));
    await tester.pumpAndSettle();

    expect(find.text('Dune'), findsOneWidget);
    expect(find.text('Inception'), findsOneWidget);
  });

  testWidgets('editing a piece from the details sheet updates its title',
      (WidgetTester tester) async {
    final ShelfProvider shelf = freshShelf();
    await tester.pumpWidget(buildApp(auth: signedIn(), shelf: shelf));
    await tester.pumpAndSettle();

    await shelf.addItem(
        title: 'Dune', category: MediaCategory.book, rating: 4.5);
    await shelf.addItem(
        title: 'Inception', category: MediaCategory.movie, rating: 5.0);
    await tester.pumpAndSettle();

    // Tall portrait covers push later cards below the fold — scroll first.
    await tester.ensureVisible(find.text('Dune'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dune'));
    await tester.pumpAndSettle();

    expect(find.text('Edit'), findsOneWidget);
    await tester.ensureVisible(find.text('Edit'));
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit this piece'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('add-title')), 'Dune Messiah');
    await tester.ensureVisible(find.byKey(const Key('add-submit')));
    await tester.tap(find.byKey(const Key('add-submit')));
    await tester.pumpAndSettle();

    // Dismiss the still-open details sheet so the grid alone is inspected.
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.text('Dune Messiah'), findsOneWidget);
    expect(find.text('Dune'), findsNothing);
  });

  testWidgets('tapping 4 stars empties the 5th (rating regression)', (
    WidgetTester tester,
  ) async {
    double rating = 5.0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return StarRatingInput(
                  value: rating,
                  onChanged: (double next) => setState(() => rating = next),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final Rect row = tester.getRect(find.byType(StarRatingInput));

    // At a full 5.0 every star is fully gold and concentric with its outline.
    final Finder clips = find.descendant(
      of: find.byType(StarRatingInput),
      matching: find.byType(ClipRect),
    );
    for (int i = 0; i < 5; i++) {
      expect(tester.getSize(clips.at(i)).width, closeTo(22.0, 0.01),
          reason: 'star $i fill should be a full icon at 5.0');
      expect(tester.getRect(clips.at(i)).left, closeTo(row.left + i * 26 + 2, 0.5),
          reason: 'star $i gold fill must be concentric with its outline');
    }

    // Simulate clicking the 4th star (its right half) from a full 5.0.
    await tester.tapAt(Offset(row.left + 3 * 26 + 20, row.top + 13));
    await tester.pumpAndSettle();

    expect(rating, 4.0);

    // The 5th star's gold fill collapses to nothing…
    expect(tester.getSize(clips.at(4)).width, closeTo(0.0, 0.01));
    // …while the first four stay full (spot-check the 2nd too).
    expect(tester.getSize(clips.at(1)).width, closeTo(22.0, 0.01));
    expect(tester.getSize(clips.at(3)).width, closeTo(22.0, 0.01));
    expect(tester.getRect(clips.at(3)).left, closeTo(row.left + 3 * 26 + 2, 0.5));
  });
}

/// Minimal in-memory [MediaRepository] — newest first, matching [ShelfProvider]'s
/// expectation that `all` is the canonical order the shelf displays.
class _MemoryMediaRepository implements MediaRepository {
  final List<MediaItem> _items = <MediaItem>[];
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  List<MediaItem> get all => List<MediaItem>.unmodifiable(_items);

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<void> add(MediaItem item) async {
    _items.insert(0, item);
    _changes.add(null);
  }

  @override
  Future<void> update(MediaItem item) async {
    final int index =
        _items.indexWhere((MediaItem other) => other.id == item.id);
    if (index != -1) {
      _items[index] = item;
      _changes.add(null);
    }
  }

  @override
  Future<void> remove(String id) async {
    _items.removeWhere((MediaItem item) => item.id == id);
    _changes.add(null);
  }

  @override
  Future<void> clear() async {
    _items.clear();
    _changes.add(null);
  }
}