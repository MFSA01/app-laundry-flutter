import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/api_config.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../widgets/api_view.dart';
import 'account_form_screen.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  int _revision = 0;
  bool _busy = false;

  Future<void> _changeStatus(int id, bool active) async {
    setState(() => _busy = true);
    try {
      await context.read<ApiService>().put(ApiConfig.users, {
        'id': id,
        'is_active': active,
      });
      _revision++;
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _create() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const AccountFormScreen(createUser: true),
      ),
    );
    if (mounted && saved == true) setState(() => _revision++);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isOwner) {
      return const Scaffold(body: Center(child: Text('Akses ditolak')));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Manajemen Pengguna')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _create,
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Tambah Pengguna'),
      ),
      body: ApiView<List<dynamic>>(
        key: ValueKey(_revision),
        load: () => context.read<ApiService>().getList(ApiConfig.users),
        builder: (users) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            const Text(
              'Menonaktifkan akun akan mengakhiri semua sesi pengguna tersebut.',
            ),
            const SizedBox(height: 12),
            for (final user in users)
              Card(
                key: ValueKey(user['id']),
                color: Colors.white,
                child: SwitchListTile(
                  title: Text(user['nama']),
                  subtitle: Text(
                    "${user['email']}\n${user['role'] == 'owner' ? 'Owner' : 'Staff'} • ${user['is_active'] == 1 ? 'Aktif' : 'Nonaktif'}",
                  ),
                  isThreeLine: true,
                  value: user['is_active'] == 1,
                  onChanged: _busy || user['id'] == auth.user!.id
                      ? null
                      : (value) => _changeStatus(user['id'], value),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
