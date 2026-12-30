import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/api_config.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class AccountFormScreen extends StatefulWidget {
  const AccountFormScreen({super.key, this.createUser = false});
  final bool createUser;

  @override
  State<AccountFormScreen> createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends State<AccountFormScreen> {
  final _form = GlobalKey<FormState>();
  String _nama = '',
      _email = '',
      _role = 'staff',
      _current = '',
      _password = '';
  String? _error;
  bool _busy = false;

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    _form.currentState!.save();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (widget.createUser) {
        await context.read<ApiService>().post(ApiConfig.users, {
          'nama': _nama,
          'email': _email,
          'password': _password,
          'role': _role,
        });
        if (mounted) Navigator.pop(context, true);
      } else {
        final auth = context.read<AuthProvider>();
        if (!await auth.changePassword(_current, _password)) {
          _error = auth.errorMessage;
        }
      }
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.createUser && !context.watch<AuthProvider>().isOwner) {
      return const Scaffold(body: Center(child: Text('Akses ditolak')));
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.createUser ? 'Tambah Pengguna' : 'Ubah Kata Sandi'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (widget.createUser) ...[
              TextFormField(
                decoration: const InputDecoration(labelText: 'Nama'),
                validator: (v) => v!.trim().isEmpty ? 'Masukkan nama' : null,
                onSaved: (v) => _nama = v!.trim(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                validator: (v) =>
                    !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v!.trim())
                    ? 'Email tidak valid'
                    : null,
                onSaved: (v) => _email = v!.trim(),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _role,
                decoration: const InputDecoration(labelText: 'Hak akses'),
                items: const [
                  DropdownMenuItem(value: 'staff', child: Text('Staff')),
                  DropdownMenuItem(value: 'owner', child: Text('Owner')),
                ],
                onChanged: (value) => _role = value!,
              ),
            ] else ...[
              const Text(
                'Setelah kata sandi diubah, Anda perlu masuk kembali di semua perangkat.',
              ),
              const SizedBox(height: 16),
              TextFormField(
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Kata sandi lama'),
                validator: (v) =>
                    v!.isEmpty ? 'Masukkan kata sandi lama' : null,
                onSaved: (v) => _current = v!,
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Kata sandi baru'),
              validator: (v) => v!.length < 8 ? 'Minimal 8 karakter' : null,
              onChanged: (v) => _password = v,
            ),
            const SizedBox(height: 16),
            TextFormField(
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Ulangi kata sandi baru',
              ),
              validator: (v) =>
                  v != _password ? 'Kata sandi tidak cocok' : null,
            ),
            const SizedBox(height: 16),
            if (_error != null)
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ElevatedButton(
              onPressed: _busy ? null : _save,
              child: Text(_busy ? 'Menyimpan…' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
