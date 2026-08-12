import 'package:flutter/foundation.dart';

/// Lightweight profile data shown in the Vault header. Auth is strictly
/// *local metadata* — collection data never leaves the device.
@immutable
class UserProfile {
  const UserProfile({
    required this.displayName,
    this.email,
    this.photoUrl,
  });

  final String displayName;
  final String? email;
  final String? photoUrl;

  /// First word of the display name, used by the greeting.
  String get firstName =>
      displayName.trim().split(RegExp(r'\s+')).first;

  /// Two-letter monogram for the avatar fallback (no network photo).
  String get monogram {
    final List<String> words =
        displayName.trim().split(RegExp(r'\s+')).where((String w) => w.isNotEmpty).toList();
    final String first = words.isEmpty ? '?' : words.first[0];
    final String last = words.length > 1 ? words.last[0] : '';
    return '$first$last'.toUpperCase();
  }
}