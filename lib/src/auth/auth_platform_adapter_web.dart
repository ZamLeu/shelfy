import 'package:flutter/material.dart';
import 'package:google_sign_in_web/web_only.dart' as gsi;
import 'package:shelfy/src/auth/auth_platform_adapter.dart';

/// Web surface — Google's own GIS button, embedded in the header.
/// Rendered only when an OAuth web client id is configured at build time.
class GoogleAuthPlatformWeb extends GoogleAuthPlatform {
  const GoogleAuthPlatformWeb();

  @override
  bool get needsRenderedButton => true;

  @override
  Widget buildButton() {
    // Outline theme: gilt-and-lamplight frame, readable on the ink header.
    return SizedBox(
      width: 196,
      height: 40,
      child: Center(
        child: gsi.renderButton(
          configuration: gsi.GSIButtonConfiguration(
            type: gsi.GSIButtonType.standard,
            theme: gsi.GSIButtonTheme.outline,
            size: gsi.GSIButtonSize.large,
            text: gsi.GSIButtonText.signinWith,
            shape: gsi.GSIButtonShape.pill,
            logoAlignment: gsi.GSIButtonLogoAlignment.left,
            minimumWidth: 196,
          ),
        ),
      ),
    );
  }
}

GoogleAuthPlatform createPlatformAdapter() => const GoogleAuthPlatformWeb();