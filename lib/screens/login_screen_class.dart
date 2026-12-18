import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:smart_laundry/screens/dashboard_screen.dart';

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

  // Akun demo: email -> (kata sandi, role).
  static const _accounts = <String, ({String password, String role})>{
    'stevi@gmail.com': (password: '12345', role: 'Owner'),
    'siti@gmail.com': (password: '12345', role: 'Staff'),
  };

  // Define a global key for the form, controllers for the email
  //and password fields, and some state variables.
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _hidePassword = true;
  String? _credentialsError;
  // Dispose of the controllers when the widget is disposed
  //to free up resources.
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Clear the credentials error when the user starts typing
  //in the email or password fields.
  void _clearCredentialsError(String value) {
    if (_credentialsError != null) {
      setState(() => _credentialsError = null);
    }
  }

  // Handle the form submission. Validate the form, check the
  // credentials,
  //and navigate to the appropriate dashboard screen.
  void _submit() {
    final form = _formKey.currentState!;
    if (!form.validate()) return;

    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text.trim().toLowerCase();

    final account = _accounts[email];
    if (account != null && account.password == password) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/dashboard'),
          builder: (_) => DashboardScreen(role: account.role),
        ),
      );
      return;
    }

    setState(() => _credentialsError = 'Email atau kata sandi salah.');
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

                                onChanged: _clearCredentialsError,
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

                                onChanged: _clearCredentialsError,
                                forceErrorText: _credentialsError,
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
                              FilledButton(
                                onPressed: _submit,

                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(0, 62),

                                  backgroundColor: _blue,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),

                                  textStyle: const TextStyle(
                                    fontSize: 23,

                                    fontWeight: FontWeight.w800,
                                  ),
                                ),

                                child: const Text('Masuk'),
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
