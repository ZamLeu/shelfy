import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart'
    show FirebaseAuth, User, UserCredential;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shelfy/src/auth/auth_platform_adapter.dart';
import 'package:shelfy/src/auth/user_profile.dart';
import 'package:shelfy/src/config/app_config.dart';

/// Optional Google metadata auth + Firebase email/password auth, plus a
/// read-only guest "preview" mode.
///
/// Deliberately lightweight: only the *profile* is read (display name / email /
/// photo for the header greeting). Shelf data stays local — nothing is pushed.
///
/// Graceful fallback rules:
///  * no configured client id  → never touch the plugin, stay offline;
///  * plugin unavailable       → swallow, stay offline;
///  * cancelled sign-in        → swallow, stay offline;
///  * a signed-out header      → always reads "My Personal Collection";
///  * Firebase unavailable     → email/password methods throw a friendly
///    [StateError] that the auth screen surfaces as a snackbar.
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    FirebaseAuth? firebaseAuth,
    GoogleAuthPlatform? platform,
    @visibleForTesting bool webOverride = false,
  })  : _firebaseAuth = firebaseAuth,
        _platform = platform ?? googleAuthPlatform,
        _isWebOverride = webOverride;

  final FirebaseAuth? _firebaseAuth;
  final GoogleAuthPlatform _platform;
  final bool _isWebOverride;

  GoogleSignIn? _signIn;
  StreamSubscription<GoogleSignInAuthenticationEvent>? _eventsSubscription;
  StreamSubscription<User?>? _firebaseSubscription;
  UserProfile? _profile;
  bool _initialized = false;
  bool _busy = false;
  bool _googleSignedIn = false;
  bool _guest = false;

  /// True when this build can talk to Firebase Auth (initialized on a
  /// supported platform). Never true in plain-dart tests.
  bool get firebaseReady => _firebaseAuth != null;

  bool get isSignedIn => _profile != null;

  /// True in read-only preview mode (guest entry from the auth screen).
  bool get isGuest => _guest;

  bool get isBusy => _busy;

  bool get needsRenderedButton => _platform.needsRenderedButton;

  /// True when this build can actually talk to Google (mobile always can;
  /// web needs a build-time web client id).
  bool get isConfigured => _isWebOverride || (!kIsWeb || kGoogleWebClientId.isNotEmpty);

  UserProfile? get profile => _profile;

  /// Test-only hook: simulates a signed-in profile without any auth backend.
  @visibleForTesting
  void setProfileForTesting(UserProfile profile) {
    _profile = profile;
    _guest = false;
    notifyListeners();
  }

  /// The GIS-branded button for web, or null when the native flow is used.
  Widget? buildWebButton() {
    if (!needsRenderedButton || !isConfigured) return null;
    return _platform.buildButton();
  }

  /// Wires the plugin, listens for auth events, and silently restores an
  /// existing session. Safe to call once at startup; failures are swallowed.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    // Listen to Firebase Auth sessions (email/password). Restores a previous
    // login on launch and reacts to sign-in / sign-out live.
    _firebaseSubscription =
        _firebaseAuth?.authStateChanges().listen(_onFirebaseAuthState);

    if (!isConfigured) return;

    try {
      _signIn = GoogleSignIn.instance;
      await _signIn!.initialize(
        clientId: kGoogleWebClientId.isEmpty ? null : kGoogleWebClientId,
      );

      _eventsSubscription =
          _signIn!.authenticationEvents.listen(_onAuthenticationEvent);
      await _restoreSession();
    } catch (e) {
      debugPrint('Shelfy: Google Sign-In unavailable — running offline ($e)');
    }
  }

  Future<void> _restoreSession() async {
    try {
      final Future<GoogleSignInAccount?>? attempt =
          _signIn?.attemptLightweightAuthentication();
      if (attempt == null) return; // Web: rely on events instead.
      final GoogleSignInAccount? account = await attempt;
      if (account != null) {
        _profile = _profileFor(account);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Shelfy: session restore failed ($e)');
    }
  }

  void _onAuthenticationEvent(GoogleSignInAuthenticationEvent event) {
    if (event is GoogleSignInAuthenticationEventSignIn) {
      _googleSignedIn = true;
      _profile = _profileFor(event.user);
    } else if (event is GoogleSignInAuthenticationEventSignOut) {
      _googleSignedIn = false;
      _profile = null;
    }
    notifyListeners();
  }

  /// Firebase Auth session listener. A signed-out Firebase event never clears a
  /// live Google session, so the two auth paths don't fight each other.
  void _onFirebaseAuthState(User? user) {
    if (user != null) {
      _profile = _profileForFirebase(user);
    } else if (!_googleSignedIn) {
      _profile = null;
    }
    notifyListeners();
  }

  UserProfile? _profileForFirebase(User user) {
    final String name = (user.displayName ?? '').trim();
    final String email = user.email ?? '';
    return UserProfile(
      displayName: name.isNotEmpty ? name : _nameFromEmail(email),
      email: email.isEmpty ? null : email,
      photoUrl: user.photoURL,
    );
  }

  String _nameFromEmail(String email) {
    if (email.isEmpty) return 'Collector';
    final String local = email.split('@').first;
    if (local.isEmpty) return 'Collector';
    return '${local[0].toUpperCase()}${local.substring(1)}';
  }

  /// Enters read-only preview mode. The vault is shown but every write action
  /// (add / edit / remove / export) routes to a "log in to save" prompt.
  void continueAsGuest() {
    _guest = true;
    _profile = null;
    notifyListeners();
  }

  /// Creates an email/password account. The [displayName] is saved to the
  /// Firebase profile so the header greeting reads "Name's Vault".
  /// Throws [FirebaseAuthException] on failure (or [StateError] without
  /// Firebase) — callers map errors via [friendlyAuthError].
  Future<void> signUpWithEmail({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final FirebaseAuth? auth = _firebaseAuth;
    if (auth == null) {
      throw StateError('Create account isn\u2019t available on this build.');
    }
    final UserCredential credential = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final String name = displayName.trim();
    if (name.isNotEmpty) {
      await credential.user?.updateProfile(displayName: name);
    }
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final FirebaseAuth? auth = _firebaseAuth;
    if (auth == null) {
      throw StateError('Sign in isn\u2019t available on this build.');
    }
    await auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  }

  Future<void> sendPasswordReset(String email) async {
    final FirebaseAuth? auth = _firebaseAuth;
    if (auth == null) {
      throw StateError('Password reset isn\u2019t available on this build.');
    }
    await auth.sendPasswordResetEmail(email: email.trim());
  }

  UserProfile? _profileFor(GoogleSignInAccount account) {
    final String? name = account.displayName?.trim();
    if (name == null || name.isEmpty) return null;
    return UserProfile(
      displayName: name,
      email: account.email,
      photoUrl: account.photoUrl,
    );
  }

  /// Interactive native sign-in (mobile / desktop). On web, use [buildWebButton].
  Future<bool> signIn() async {
    if (_busy || !_initialized || _signIn == null || isSignedIn) return false;
    if (!_signIn!.supportsAuthenticate()) return false;

    _busy = true;
    notifyListeners();
    try {
      final GoogleSignInAccount account = await _signIn!.authenticate();
      _profile = _profileFor(account);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Shelfy: sign-in cancelled or failed ($e)');
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    try {
      if (_signIn != null) {
        if (needsRenderedButton) {
          await _signIn!.disconnect();
        } else {
          await _signIn!.signOut();
        }
      }
    } catch (e) {
      debugPrint('Shelfy: sign-out failed ($e)');
    } finally {
      _googleSignedIn = false;
      _guest = false;
      _profile = null;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    unawaited(_eventsSubscription?.cancel());
    unawaited(_firebaseSubscription?.cancel());
    super.dispose();
  }
}