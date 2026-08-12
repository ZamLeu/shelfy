import 'package:flutter/painting.dart' show BoxShadow, Color, Offset;

/// The Shelfy palette — candy-bright, sticker-fresh, high-contrast.
///
/// A light home base (`paper`) with chunky near-black outlines (`ink`),
/// electric violet, bubblegum pink and happy-yellow accents. Category tints
/// stay reserved for *data encoding*; everything else lives in the candy
/// family, always with a bold ink outline so no surface ever floats.
abstract final class AppColors {
  AppColors._();

  /// Thick cartoon outline & near-black primary text.
  static const Color ink = Color(0xFF121214);

  /// Page background — warm paper white.
  static const Color paper = Color(0xFFFCFDF6);

  /// Shelf canvas surface.
  static const Color canvas = Color(0xFFFFFFFF);

  /// Raised panels / chips / dividers — soft periwinkle cream.
  static const Color canvasLiner = Color(0xFFF1ECFF);

  /// Primary text — near-black plum.
  static const Color lamp = Color(0xFF201C26);

  /// Secondary text — soft slate plum.
  static const Color parchment = Color(0xFF6E6A78);

  /// Mint table-edge for the shelf baseline.
  static const Color oak = Color(0xFF3ED79E);
  static const Color oakLight = Color(0xFFA5EFD5);
  static const Color oakEdge = Color(0xFF121214);

  /// Star gold — ratings, seals.
  static const Color gilt = Color(0xFFFFC83D);

  /// Electric violet — primary accent, category picker, FAB.
  static const Color violet = Color(0xFF9E77F3);

  /// Bubblegum pink — the "Add to your shelf" CTA.
  static const Color pink = Color(0xFFFF7DB4);

  /// Faint happy yellow — sticker patches, text-field fills.
  static const Color lemon = Color(0xFFFFF9E0);

  /// Error / destructive — candy coral.
  static const Color rose = Color(0xFFFF5D7A);

  /// Category pigment — tangerine for books.
  static const Color amber = Color(0xFFFFAE5E);

  /// Category pigment — violet for films.
  static const Color slate = Color(0xFF9E77F3);

  /// Category pigment — mint for games.
  static const Color moss = Color(0xFF3ED79E);

  /// Subtle hairline for interior dividers (ink at low opacity).
  static const Color line = Color(0x14121214);

  /// The shared page gutter (also used by the export composite).
  static const double pageGutter = 16.0;

  /// Crisp sticker/patch shadow — a tight ink offset plus soft falloff.
  static const List<BoxShadow> stickerShadow = <BoxShadow>[
    BoxShadow(color: Color(0xFF121214), blurRadius: 0, offset: Offset(0, 4)),
    BoxShadow(color: Color(0x2E121214), blurRadius: 12, offset: Offset(0, 6)),
  ];

  /// Deep shadow used beneath raised surfaces.
  static const List<BoxShadow> deepShadow = <BoxShadow>[
    BoxShadow(color: Color(0x14121214), blurRadius: 26, offset: Offset(0, 14)),
    BoxShadow(color: Color(0x2E121214), blurRadius: 8, offset: Offset(0, 6)),
  ];
}