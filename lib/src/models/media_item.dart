import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Color;

import 'package:hive/hive.dart';

/// The three shelved genres. Colors are *data encoding* pigments, not chrome.
enum MediaCategory {
  book('B', 'Book', 'Books', 0xFFFFAE5E, '📚'),
  movie('M', 'Movie', 'Films', 0xFF9E77F3, '🎬'),
  game('G', 'Game', 'Games', 0xFF3ED79E, '🎮');

  const MediaCategory(this.stamp, this.label, this.pluralLabel, this.tint, this.emoji);

  /// Single-letter stamp used on catalog tags, e.g. `B·00412`.
  final String stamp;

  /// Short label for the add dialog and detail sheets.
  final String label;

  /// Plural form used by the header catalog line.
  final String pluralLabel;

  /// Category pigment as an ARGB int (so the model stays import-light).
  final int tint;

  /// Flat vector emoji — the sticker-picker face, fallback covers, badges.
  final String emoji;

  Color get color => Color(tint);

  /// Soft pastel derived from [color] — sticker-card fills and chips.
  Color get pastel => Color.lerp(color, const Color(0xFFFFFFFF), 0.84)!;
}

/// A single shelved piece. Immutable; persisted verbatim through [MediaItemAdapter].
class MediaItem {
  MediaItem({
    required this.id,
    required this.title,
    required this.category,
    required this.imageUrl,
    this.coverBytes,
    required this.rating,
    required this.addedAt,
    this.notes,
  });

  final String id;

  /// Display title, 1–3 short lines.
  final String title;

  final MediaCategory category;

  /// Remote cover URL, or empty to render the catalog (fallback) cover.
  final String imageUrl;

  /// Device-imported cover bytes (JPG/PNG) when the piece has no remote URL.
  final Uint8List? coverBytes;

  /// True when a device-imported cover is attached.
  bool get hasLocalCover => (coverBytes?.isNotEmpty ?? false);

  /// Collector's rating, 1.0–5.0 in half steps.
  final double rating;

  /// When the piece was shelved (drives catalog ordering and date stamps).
  final DateTime addedAt;

  /// Optional private notes shown only in the detail sheet.
  final String? notes;

  /// A best-effort unique id for this device's shelf.
  static String generateId() {
    final math.Random random = math.Random();
    return '${DateTime.now().microsecondsSinceEpoch}-${random.nextInt(0xFFFFFF)}';
  }

  @override
  bool operator ==(Object other) => other is MediaItem && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// [TypeAdapter] for [MediaItem] — the shelf is stored under Hive key `media`.
class MediaItemAdapter extends TypeAdapter<MediaItem> {
  @override
  final int typeId = 0;

  @override
  MediaItem read(BinaryReader reader) {
    final String id = reader.readString();
    final String title = reader.readString();
    final MediaCategory category = MediaCategory.values[reader.readInt()];
    final String imageUrl = reader.readString();
    final double rating = reader.readDouble();
    final DateTime addedAt = DateTime.fromMicrosecondsSinceEpoch(reader.readInt());
    final String? notes = reader.readBool() ? reader.readString() : null;
    final Uint8List? coverBytes =
        reader.availableBytes > 0 && reader.readBool() ? reader.readByteList() : null;
    return MediaItem(
      id: id,
      title: title,
      category: category,
      imageUrl: imageUrl,
      coverBytes: coverBytes,
      rating: rating,
      addedAt: addedAt,
      notes: notes,
    );
  }

  @override
  void write(BinaryWriter writer, MediaItem obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.title);
    writer.writeInt(obj.category.index);
    writer.writeString(obj.imageUrl);
    writer.writeDouble(obj.rating);
    writer.writeInt(obj.addedAt.microsecondsSinceEpoch);
    writer.writeBool(obj.notes != null);
    if (obj.notes != null) {
      writer.writeString(obj.notes!);
    }
    writer.writeBool(obj.coverBytes != null);
    if (obj.coverBytes != null) {
      writer.writeByteList(obj.coverBytes!);
    }
  }
}