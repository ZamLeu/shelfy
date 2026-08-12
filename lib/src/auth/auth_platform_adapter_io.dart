import 'package:flutter/material.dart';

import 'auth_platform_adapter.dart';

/// Native (io / mobile / desktop) surface: no SDK button — authentication
/// starts from a plain header tap.
class GoogleAuthPlatformIo extends GoogleAuthPlatform {
  const GoogleAuthPlatformIo();

  @override
  bool get needsRenderedButton => false;

  @override
  Widget? buildButton() => null;
}

GoogleAuthPlatform createPlatformAdapter() => const GoogleAuthPlatformIo();