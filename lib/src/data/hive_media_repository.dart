import 'package:hive/hive.dart';
import 'package:shelfy/src/data/media_repository.dart';
import 'package:shelfy/src/models/media_item.dart';

/// Hive-backed [MediaRepository]. Pure Dart, codegen-free, and testable on
/// plain `dart test` (Hive.init with a temp dir) — no Flutter channels.
class HiveMediaRepository implements MediaRepository {
  HiveMediaRepository(this._box);

  final Box<MediaItem> _box;

  @override
  List<MediaItem> get all {
    final List<MediaItem> items = _box.values.toList();
    items.sort((MediaItem a, MediaItem b) => b.addedAt.compareTo(a.addedAt));
    return items;
  }

  @override
  Stream<void> get changes => _box.watch().map((BoxEvent _) {});

  @override
  Future<void> add(MediaItem item) => _box.put(item.id, item);

  @override
  Future<void> update(MediaItem item) => _box.put(item.id, item);

  @override
  Future<void> remove(String id) => _box.delete(id);

  @override
  Future<void> clear() => _box.clear();
}