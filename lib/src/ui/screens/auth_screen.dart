import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:shelfy/src/auth/auth_errors.dart';
import 'package:shelfy/src/providers/auth_provider.dart';
import 'package:shelfy/src/theme/app_colors.dart';

/// Full-screen gate shown until the user signs in or enters preview mode:
/// a sticker-fresh login / signup form plus a Google option and a guest door.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

/// Pushes [AuthScreen] onto the current stack (used from the header chip or
/// guest prompts while the vault is visible). Popping back happens on success.
Future<void> pushAuthScreen(BuildContext context) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const AuthScreen()),
  );
}

/// Bottom-sheet prompt shown to guests when they try to save a piece.
Future<void> showAuthPrompt(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _AuthPromptSheet(),
  );
}

class _AuthPromptSheet extends StatelessWidget {
  const _AuthPromptSheet();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text('🔒',
              style: TextStyle(fontSize: 30), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            'Save pieces to your shelf',
            textAlign: TextAlign.center,
            style: GoogleFonts.chewy(fontSize: 20, color: AppColors.ink),
          ),
          const SizedBox(height: 6),
          Text(
            'Create a free account to add, edit and remove items \u2014 or log '
            'in if you already have one.',
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              fontSize: 12.5,
              height: 1.45,
              color: AppColors.parchment,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              pushAuthScreen(context);
            },
            child: const Text('Log in or create an account'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Continue browsing'),
          ),
        ],
      ),
    );
  }
}
class _AuthScreenState extends State<AuthScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _signUpMode = false;
  bool _obscurePassword = true;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final AuthProvider auth = context.read<AuthProvider>();
    try {
      if (_signUpMode) {
        await auth.signUpWithEmail(
          displayName: _name.text,
          email: _email.text,
          password: _password.text,
        );
      } else {
        await auth.signInWithEmail(
          email: _email.text,
          password: _password.text,
        );
      }
      if (!mounted) return;
      // Session is live — leave any pushed route; the AuthGate swaps home.
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    } on Object catch (error) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(friendlyAuthError(error))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendReset() async {
    final TextEditingController resetEmail =
        TextEditingController(text: _email.text.trim());
    final String? email = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Reset your password'),
        content: TextField(
          key: const Key('reset-email'),
          controller: resetEmail,
          autofocus: true,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Account email'),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(resetEmail.text.trim()),
            child: const Text('Send reset email'),
          ),
        ],
      ),
    );
    resetEmail.dispose();
    if (email == null || email.isEmpty) return;
    if (!mounted) return;

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<AuthProvider>().sendPasswordReset(email);
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Password reset email sent \u2014 check your inbox.'),
        ),
      );
    } on Object catch (error) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(friendlyAuthError(error))));
    }
  }

  void _guestEntry() {
    context.read<AuthProvider>().continueAsGuest();
  }

  Future<void> _googleSignIn() async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final AuthProvider auth = context.read<AuthProvider>();
    if (!auth.isConfigured) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text("Google Sign-In isn't configured on this build."),
        ),
      );
      return;
    }
    final bool ok = await auth.signIn();
    if (!ok && mounted) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Sign-in unavailable \u2014 continuing offline.'),
        ),
      );
    }
  }
@override
  Widget build(BuildContext context) {
    final AuthProvider auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _wordmark(),
                    const SizedBox(height: 10),
                    Text(
                      _signUpMode ? 'Create your shelf' : 'Welcome back to your vault',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.chewy(fontSize: 24, color: AppColors.ink),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _signUpMode
                          ? 'Make an account to save every piece you love.'
                          : 'Log in to keep saving pieces to your shelf.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.outfit(fontSize: 12.5, color: AppColors.parchment),
                    ),
                    const SizedBox(height: 22),
                    _modeSwitch(),
                    const SizedBox(height: 20),
                    if (_signUpMode) ...<Widget>[
                      TextFormField(
                        key: const Key('auth-name'),
                        controller: _name,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Name',
                          hintText: 'e.g. Azam',
                        ),
                        validator: (String? value) =>
                            (value == null || value.trim().isEmpty)
                                ? 'What should we call you?'
                                : null,
                      ),
                      const SizedBox(height: 14),
                    ],
                    TextFormField(
                      key: const Key('auth-email'),
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const <String>[AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        hintText: 'you@example.com',
                      ),
                      validator: (String? value) {
                        final String email = (value ?? '').trim();
                        if (email.isEmpty) return 'Enter your email.';
                        final RegExp pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                        return pattern.hasMatch(email)
                            ? null
                            : 'That email doesn\u2019t look right.';
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('auth-password'),
                      controller: _password,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      autofillHints: <String>[
                        _signUpMode ? AutofillHints.newPassword : AutofillHints.password,
                      ],
                      decoration: InputDecoration(
                        labelText: 'Password',
                        hintText: 'At least 6 characters',
                        suffixIcon: IconButton(
                          key: const Key('auth-toggle-visibility'),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 20,
                          ),
                          onPressed: () =>
                              setState(() => _obscurePassword = !_obscurePassword),
                        ),
                      ),
                      validator: (String? value) {
                        final String password = value ?? '';
                        if (password.isEmpty) return 'Enter your password.';
                        if (_signUpMode && password.length < 6) {
                          return 'Password must be at least 6 characters.';
                        }
                        return null;
                      },
                    ),
if (!_signUpMode)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          key: const Key('auth-forgot'),
                          onPressed: _busy ? null : _sendReset,
                          child: const Text('Forgot password?'),
                        ),
                      ),
                    const SizedBox(height: 16),
                    FilledButton(
                      key: const Key('auth-submit'),
                      onPressed: _busy ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.pink,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(color: AppColors.ink, width: 2),
                        ),
                      ),
                      child: _busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.ink,
                              ),
                            )
                          : Text(
                              _signUpMode ? 'Create account' : 'Log in',
                              style: GoogleFonts.outfit(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: <Widget>[
                        const Expanded(child: Divider(color: AppColors.line)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'OR',
                            style: GoogleFonts.outfit(
                              fontSize: 10,
                              letterSpacing: 2,
                              fontWeight: FontWeight.w800,
                              color: AppColors.parchment,
                            ),
                          ),
                        ),
                        const Expanded(child: Divider(color: AppColors.line)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _googleOption(auth),
                    const SizedBox(height: 10),
                    TextButton(
                      key: const Key('auth-guest'),
                      onPressed: _busy ? null : _guestEntry,
                      child: Text(
                        'Continue as guest',
                        style: GoogleFonts.outfit(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.parchment,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
Widget _modeSwitch() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.ink, width: 2),
      ),
      child: Row(
        children: <Widget>[
          Expanded(child: _modeButton('LOG IN', false)),
          Expanded(child: _modeButton('SIGN UP', true)),
        ],
      ),
    );
  }

  Widget _modeButton(String label, bool isSignUp) {
    final bool active = _signUpMode == isSignUp;
    return InkWell(
      key: Key(isSignUp ? 'auth-mode-signup' : 'auth-mode-login'),
      customBorder: const StadiumBorder(),
      onTap: _busy ? null : () => setState(() => _signUpMode = isSignUp),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: active ? AppColors.violet : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          boxShadow: active ? AppColors.stickerShadow : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.outfit(
            fontSize: 12,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w800,
            color: active ? Colors.white : AppColors.parchment,
          ),
        ),
      ),
    );
  }

  Widget _googleOption(AuthProvider auth) {
    final Widget? serverButton = auth.buildWebButton();
    if (serverButton != null) return serverButton;
    return OutlinedButton.icon(
      key: const Key('auth-google'),
      onPressed: _busy ? null : _googleSignIn,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 13),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.ink, width: 2),
        ),
        backgroundColor: AppColors.canvas,
      ),
      icon: const Icon(Icons.g_mobiledata, size: 24, color: AppColors.violet),
      label: const Text('Continue with Google'),
    );
  }

  Widget _wordmark() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          'SHELFY',
          textAlign: TextAlign.center,
          style: GoogleFonts.bungee(
            fontSize: 30,
            letterSpacing: 1.2,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 6),
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _Dot(color: AppColors.violet),
            SizedBox(width: 5),
            _Dot(color: AppColors.pink),
            SizedBox(width: 5),
            _Dot(color: AppColors.gilt),
          ],
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.ink, width: 1.4),
      ),
    );
  }
}
