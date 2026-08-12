import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shelfy/src/data/media_repository.dart';
import 'package:shelfy/src/models/media_item.dart';

/// Single source of truth for the shelf UI. Watches the repository and
/// re-broadcasts every change to dependents via [ChangeNotifier].
class ShelfProvider extends ChangeNotifier {
  ShelfProvider(this._repository);

  final MediaRepository _repository;

  StreamSubscription<void>? _subscription;
  List<MediaItem> _items = const <MediaItem>[];
  bool _loading = true;
  MediaCategory? _filter;

  List<MediaItem> get items => _items;

  /// The active category filter (null = whole shelf).
  MediaCategory? get filter => _filter;

  bool get isFiltered => _filter != null;

  /// Items the grid should draw: the whole shelf, or only the filtered
  /// category when a filter badge is selected.
  List<MediaItem> get visibleItems => _filter == null
      ? _items
      : _items
          .where((MediaItem item) => item.category == _filter)
          .toList();

  bool get isLoading => _loading;

  bool get isEmpty => _items.isEmpty;

  int get totalCount => _items.length;

  MediaItem? itemById(String id) {
    for (final MediaItem item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  int countFor(MediaCategory category) =>
      _items.where((MediaItem item) => item.category == category).length;

  /// Toggles the category filter. UI taps a selected badge again to clear it.
  void setFilter(MediaCategory? category) {
    if (_filter == category) return;
    _filter = category;
    notifyListeners();
  }

  /// Attach to the repository's change stream. Called once after construction.
  void start() {
    _subscription ??= _repository.changes.listen((_) => _refresh());
    _refresh();
  }

  void _refresh() {
    _items = _repository.all;
    _loading = false;
    notifyListeners();
  }

  /// Validates and shelves a new piece. Returns the stored item on success.
  Future<MediaItem?> addItem({
    required String title,
    required MediaCategory category,
    String imageUrl = '',
    Uint8List? coverBytes,
    required double rating,
    String? notes,
  }) async {
    final String trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return null;

    final String trimmedImage = imageUrl.trim();
    if (trimmedImage.isNotEmpty && !_looksLikeUrl(trimmedImage)) return null;

    final String? trimmedNotes = notes?.trim();
    final MediaItem item = MediaItem(
      id: MediaItem.generateId(),
      title: trimmedTitle,
      category: category,
      imageUrl: trimmedImage,
      coverBytes: coverBytes,
      rating: rating.clamp(1.0, 5.0),
      addedAt: DateTime.now(),
      notes: (trimmedNotes == null || trimmedNotes.isEmpty) ? null : trimmedNotes,
    );
    await _repository.add(item);
    return item;
  }

  Future<void> removeItem(String id) => _repository.remove(id);

  /// Updates an existing piece in place (title, category, rating, notes and
  /// cover). Returns false when the piece is gone or validation fails.
  Future<bool> updateItem({
    required String id,
    required String title,
    required MediaCategory category,
    String imageUrl = '',
    Uint8List? coverBytes,
    bool clearCover = false,
    required double rating,
    String? notes,
  }) async {
    final MediaItem? existing = itemById(id);
    if (existing == null) return false;

    final String trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return false;

    final String trimmedImage = imageUrl.trim();
    if (trimmedImage.isNotEmpty && !_looksLikeUrl(trimmedImage)) return false;

    final String? trimmedNotes = notes?.trim();
    final Uint8List? nextCover =
        clearCover ? null : (coverBytes ?? existing.coverBytes);

    final MediaItem updated = MediaItem(
      id: existing.id,
      title: trimmedTitle,
      category: category,
      imageUrl: trimmedImage,
      coverBytes: nextCover,
      rating: rating.clamp(1.0, 5.0),
      addedAt: existing.addedAt,
      notes: (trimmedNotes == null || trimmedNotes.isEmpty) ? null : trimmedNotes,
    );
    await _repository.update(updated);
    return true;
  }

  static bool _looksLikeUrl(String value) {
    final Uri? uri = Uri.tryParse(value);
    return uri != null && (uri.hasScheme || uri.hasAuthority);
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}