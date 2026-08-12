import 'package:firebase_auth/firebase_auth.dart';

/// Maps Firebase Auth failures to friendly, human-readable copy for snackbars
/// and inline errors. Anything unexpected falls back to a generic message.
String friendlyAuthError(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'An account with this email already exists. Try logging in instead.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'That email address doesn\u2019t look valid.';
      case 'user-not-found':
        return 'No account found for that email. Create one first.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email or password is incorrect.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Wait a moment and try again.';
      case 'network-request-failed':
        return 'No internet connection. Check your connection and try again.';
      case 'operation-not-allowed':
        return 'Email/password sign-in isn\u2019t enabled in Firebase Console yet.';
      default:
        return 'Something went wrong (${error.code}). Please try again.';
    }
  }
  if (error is StateError && error.message.isNotEmpty) {
    return error.message;
  }
  return 'Something went wrong. Please try again.';
}
