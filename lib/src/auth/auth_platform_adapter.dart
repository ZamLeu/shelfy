import 'package:flutter/material.dart';

import 'auth_platform_adapter_io.dart'
    if (dart.library.js_interop) 'auth_platform_adapter_web.dart';

/// Platform-dependent Google Sign-In surface.
///
/// Google's Identity Services (GIS) renders its own branded button as a
/// Flutter [Widget] via `HtmlElementView` — that's the **web** story. On
/// io/mobile builds sign-in is the native interactive flow and the header
/// merely triggers it, so no button widget is supplied.
abstract class GoogleAuthPlatform {
  const GoogleAuthPlatform();

  /// Whether this platform signs in through the GIS-rendered button.
  bool get needsRenderedButton;

  /// The GIS button widget, or null on platforms using native flows.
  Widget? buildButton();
}

/// Active adapter for the current platform.
final GoogleAuthPlatform googleAuthPlatform = createPlatformAdapter();