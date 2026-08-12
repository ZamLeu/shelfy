// Shelfy smoke tests — verify the app boots with an empty shelf, renders a
// shelved card, and opens the add dialog. Uses an in-memory repository so the
// suite runs without Hive or platform plugins.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:shelfy/src/data/media_repository.dart';
import 'package:shelfy/src/models/media_item.dart';
import 'package:shelfy/src/providers/auth_provider.dart';
import 'package:shelfy/src/providers/shelf_provider.dart';
import 'package:shelfy/src/services/export_service.dart';
import 'package:shelfy/src/ui/shelfy_app.dart';

void main() {
  setUp(() {
    // Fonts are fetched at runtime in release; tests stay offline and use the
    // built-in fallbacks so no HTTP or pending timers leak into the suite.
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget buildApp(ShelfProvider shelf) {
    return ShelfyApp(
      shelfProvider: shelf,
      authProvider: AuthProvider(),
      exportService: ExportService(),
    );
  }

  testWidgets('boots to the empty-shelf callout with the offline greeting',
      (WidgetTester tester) async {
    final ShelfProvider shelf =
        ShelfProvider(_MemoryMediaRepository())..start();
    await tester.pumpWidget(buildApp(shelf));
    await tester.pumpAndSettle();

    expect(find.text('SHELFY'), findsOneWidget);
    expect(find.text('My Personal Collection'), findsOneWidget);
    expect(find.text('YOUR CABINET AWAITS ITS FIRST PIECE'), findsOneWidget);
    expect(find.text('The shelf is empty.'), findsOneWidget);
  });

  testWidgets('shelving an item renders a card and updates the count badges',
      (WidgetTester tester) async {
    final ShelfProvider shelf =
        ShelfProvider(_MemoryMediaRepository())..start();
    await tester.pumpWidget(buildApp(shelf));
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
    final ShelfProvider shelf =
        ShelfProvider(_MemoryMediaRepository())..start();
    await tester.pumpWidget(buildApp(shelf));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('fab-add')));
    await tester.pumpAndSettle();

    expect(find.text('Add to your shelf'), findsNWidgets(2)); // title + CTA
    expect(find.text('Reserve a piece of your collection.'), findsOneWidget);
    expect(find.byKey(const Key('add-submit')), findsOneWidget);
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
