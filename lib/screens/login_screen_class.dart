import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

// The state for the LoginScreen widget.
class _LoginScreenState extends State<LoginScreen> {
  // Define some static colors for the login screen.
  static const _ink = Color(0xFF081638);
  static const _muted = Color(0xFF3F4967);
  static const _blue = Color(0xFF0757D6);

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await context.read<AuthProvider>().login(
      _emailController.text.trim(),
      _passwordController.text,
    );
  }

  // Define a helper method to create the input decoration
  //for the email and password fields.
  InputDecoration _fieldDecoration({
    required String hint,
    required IconData icon,
    Widget? action,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFC3D0E6)),
    );

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _muted),
      prefixIcon: Icon(icon, color: _muted, size: 27),
      prefixIconConstraints: const BoxConstraints(minWidth: 60),
      suffixIcon: action,
      filled: true,
      fillColor: const Color(0xFFFCFDFF),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: _blue, width: 2),
      ),
    );
  }

  // Build the login screen UI. Use a Scaffold with a Stack to
  // create the layout,
  // and a Form with TextFormFields for the email and password
  // inputs.
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFFEEF4FD),
      body: Stack(
        fit: StackFit.expand,
        children: [
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final gapScale = (constraints.maxHeight / 970).clamp(0.45, 1.0);
                final headlineSize = math
                    .min(40.0, (constraints.maxWidth - 36) / 7.8)
                    .clamp(22.0, 40.0)
                    .toDouble();

                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(18, 113 * gapScale, 18, 32),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 380),
                      child: AutofillGroup(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Center(
                                child: Image.asset(
                                  'assets/logo.png',
                                  width: 76,
                                  height: 77,
                                ),
                              ),

                              const Text(
                                'SmartLaundry',

                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFF093A9F),

                                  fontSize: 33,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -1,
                                  height: 1.1,
                                ),
                              ),

                              SizedBox(height: 51 * gapScale),
                              Text(
                                'Selamat Datang',

                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _ink,

                                  fontSize: headlineSize,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -1,
                                  height: 1.12,
                                ),
                              ),

                              const SizedBox(height: 8),
                              const Text(
                                'Masuk ke akun SmartLaundry',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: _muted, fontSize: 20),
                              ),

                              SizedBox(height: 46 * gapScale),
                              const _FieldLabel('Email'),
                              TextFormField(
                                controller: _emailController,

                                enabled: !auth.isLoading,
                                style: const TextStyle(
                                  color: _ink,
                                  fontSize: 19,
                                ),

                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                                autocorrect: false,

                                decoration: _fieldDecoration(
                                  hint: 'nama@email.com',
                                  icon: Icons.mail_outline,
                                ),

                                validator: (value) {
                                  final email = value?.trim() ?? '';
                                  if (email.isEmpty) return 'Masukkan email.';
                                  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                      .hasMatch(email)) {
                                    return 'Masukkan alamat email yang valid.';
                                  }

                                  return null;
                                },
                              ),

                              SizedBox(height: 23 * gapScale),
                              const _FieldLabel('Kata Sandi'),
                              TextFormField(
                                controller: _passwordController,

                                enabled: !auth.isLoading,

                                style: const TextStyle(
                                  color: _ink,
                                  fontSize: 19,
                                ),

                                obscureText: _hidePassword,
                                autofillHints: const [AutofillHints.password],
                                textInputAction: TextInputAction.done,
                                autocorrect: false,
                                enableSuggestions: false,
                                onFieldSubmitted: (_) => _submit(),
                                decoration: _fieldDecoration(
                                  hint: 'password',

                                  icon: Icons.lock_outline,
                                  action: IconButton(
                                    tooltip: _hidePassword
                                        ? 'Tampilkan kata sandi'
                                        : 'Sembunyikan kata sandi',
                                    onPressed: () => setState(
                                      () => _hidePassword = !_hidePassword,
                                    ),

                                    icon: Icon(
                                      _hidePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: _muted,
                                    ),
                                  ),
                                ),

                                validator: (value) =>
                                    value == null || value.isEmpty
                                    ? 'Masukkan kata sandi.'
                                    : null,
                              ),

                              SizedBox(height: 41 * gapScale),
                              if (auth.errorMessage != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 14),
                                  child: Semantics(
                                    liveRegion: true,
                                    child: Text(
                                      auth.errorMessage!,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .error,
                                      ),
                                    ),
                                  ),
                                ),
                              FilledButton(
                                onPressed: auth.isLoading ? null : _submit,

                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(0, 62),

                                  backgroundColor: _blue,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),

                                  textStyle: const TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: 23,

                                    fontWeight: FontWeight.w800,
                                  ),
                                ),

                                child: auth.isLoading
                                    ? const SizedBox.square(
                                        dimension: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 3,
                                        ),
                                      )
                                    : const Text('Masuk'),
                              ),
                              const SizedBox(height: 18),
                              const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.verified_user_outlined,
                                    size: 17,
                                    color: _muted,
                                  ),
                                  SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      'Autentikasi melalui REST API',
                                      style: TextStyle(color: _muted),
                                    ),
                                  ),
                                ],
                              ),
                              if (auth.canRetry)
                                TextButton(
                                  onPressed: auth.isLoading
                                      ? null
                                      : auth.initialize,
                                  child: const Text(
                                    'Coba validasi sesi kembali',
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// A private widget for the field label, used in the login form.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        label,
        style: const TextStyle(
          color: _LoginScreenState._ink,
          fontWeight: FontWeight.w800,
          fontSize: 19,
        ),
      ),
    );
  }
}
