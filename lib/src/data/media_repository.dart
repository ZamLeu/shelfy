import 'package:shelfy/src/models/media_item.dart';

/// Persistence boundary for the shelf. Implementations must emit a change
/// on [changes] after any mutation so the UI can refresh itself.
abstract interface class MediaRepository {
  /// All shelved items, newest first.
  List<MediaItem> get all;

  /// Fires after every add / update / remove / clear.
  Stream<void> get changes;

  Future<void> add(MediaItem item);

  Future<void> update(MediaItem item);

  Future<void> remove(String id);

  Future<void> clear();
}