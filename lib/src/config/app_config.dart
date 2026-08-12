/// Build-time configuration for Shelfy.
///
/// Google Sign-In is optional. On the web the GIS SDK requires a *web* client
/// id; provide one at build/run time so the header renders the Google button:
///
/// ```sh
/// flutter run -d chrome --dart-define=GOOGLE_WEB_CLIENT_ID=1234.apps.googleusercontent.com
/// ```
///
/// Mobile builds pull their client id from the platform configuration
/// (Android: `google-services.json` / iOS: `GoogleService-Info.plist`). A build
/// without a configured id simply runs offline — the greeting stays
/// "My Personal Collection" and no Google surfaces are shown.
const String kGoogleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');