import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import 'edit_profile_screen.dart';
import 'account_form_screen.dart';
import 'login_history_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late String _name, _role, _email, _whatsapp, _branch;
  late final Future<bool> _hasBiometrics;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider?>();
    final user = auth?.user;
    _name = user?.nama ?? '';
    _role = user?.roleLabel ?? '';
    _email = user?.email ?? '';
    _whatsapp = user?.telepon ?? '';
    _branch = user?.cabang ?? '';
    _hasBiometrics = auth?.supportsBiometrics() ?? Future.value(false);
  }

  void _showError(AuthProvider auth) {
    if (!mounted || !auth.isAuthenticated) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(auth.errorMessage ?? 'Gagal menyimpan perubahan')),
    );
  }

  static const _red = Color(0xFFDA1E28);

  bool _notificationsOn = true;

  Future<void> _editProfil() async {
    final auth = context.read<AuthProvider?>();
    final hasil = await Navigator.push<ProfileData>(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(
          emailReadOnly: auth != null,
          profil: ProfileData(
            nama: _name,
            email: _email,
            telepon: _whatsapp,
            namaLaundry: _branch,
          ),
        ),
      ),
    );

    if (!mounted || hasil == null) return;

    if (auth != null &&
        !await auth.updateProfile(
          hasil.nama,
          hasil.telepon,
          hasil.namaLaundry,
        )) {
      _showError(auth);
      return;
    }
    if (!mounted) return;
    setState(() {
      _name = hasil.nama;
      _email = hasil.email;
      _whatsapp = hasil.telepon;
      _branch = hasil.namaLaundry;
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Profil berhasil diperbarui.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _confirmLogout({bool all = false}) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(all ? 'Keluar dari semua perangkat?' : 'Keluar dari akun?'),
        content: const Text(
          'Anda perlu masuk kembali untuk mengakses SmartLaundry.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: _red),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (shouldLogout != true || !mounted) return;

    final auth = context.read<AuthProvider>();
    if (!await auth.logout(all: all)) _showError(auth);
  }

  void _showUnavailable(String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$feature belum tersedia.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider?>();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ProfileHeader(nama: _name, role: _role, email: _email),
              const SizedBox(height: 16),
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Informasi Akun',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _InfoRow(
                      icon: Icons.person_outline,
                      label: 'Nama Lengkap',
                      value: _name,
                    ),
                    const SizedBox(height: 12),
                    _InfoRow(
                      icon: Icons.chat_bubble_outline,
                      label: 'Nomor WhatsApp',
                      value: _whatsapp.isEmpty ? 'Belum diisi' : _whatsapp,
                    ),
                    const SizedBox(height: 12),
                    _InfoRow(
                      icon: Icons.storefront_outlined,
                      label: 'Cabang',
                      value: _branch,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _editProfil,
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text(
                        'Edit Profil',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primary,
                        minimumSize: const Size(0, 48),
                        side: BorderSide(
                          color: AppTheme.primary.withValues(alpha: 0.5),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _Card(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _MenuRow(
                      icon: Icons.lock_outline,
                      label: 'Ubah Kata Sandi',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AccountFormScreen(),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    _MenuRow(
                      icon: Icons.history,
                      label: 'Riwayat Login',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LoginHistoryScreen(),
                        ),
                      ),
                    ),
                    if (auth != null)
                      FutureBuilder<bool>(
                        future: _hasBiometrics,
                        builder: (context, snapshot) {
                          if (snapshot.data != true) {
                            return const SizedBox.shrink();
                          }
                          return _MenuRow(
                            icon: Icons.fingerprint,
                            label: 'Biometrik saat membuka aplikasi',
                            trailing: Switch(
                              value: auth.biometricLock,
                              onChanged: auth.isLoading
                                  ? null
                                  : (value) async {
                                      if (!await auth.setBiometricLock(value)) {
                                        _showError(auth);
                                      }
                                    },
                            ),
                          );
                        },
                      ),
                    const Divider(height: 1),
                    _MenuRow(
                      icon: Icons.devices,
                      label: 'Keluar dari semua perangkat',
                      onTap: () => _confirmLogout(all: true),
                    ),
                    const Divider(height: 1),
                    _MenuRow(
                      icon: Icons.notifications_none,
                      label: 'Notifikasi',
                      trailing: Switch(
                        value: _notificationsOn,
                        activeThumbColor: AppTheme.primary,
                        onChanged: (value) =>
                            setState(() => _notificationsOn = value),
                      ),
                    ),
                    const Divider(height: 1),
                    _MenuRow(
                      icon: Icons.help_outline,
                      label: 'Bantuan',
                      onTap: () => _showUnavailable('Bantuan'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: auth == null || auth.isLoading
                    ? null
                    : () => _confirmLogout(),
                icon: const Icon(Icons.logout, size: 18),
                label: const Text(
                  'Keluar dari Akun',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _red,
                  minimumSize: const Size(0, 52),
                  side: BorderSide(color: _red.withValues(alpha: 0.5)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final String nama;
  final String role;
  final String email;

  const _ProfileHeader({
    required this.nama,
    required this.role,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primary, const Color(0xFF093A9F)],
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/staff.png',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.person,
                  size: 48,
                  color: Color(0xFF6B7793),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            nama,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              role,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.mail_outline,
                size: 14,
                color: Colors.white.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  email,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: const Color(0xFF6B7793)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFF6B7793), fontSize: 14),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppTheme.textPrimary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            trailing ??
                const Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: Color(0xFF6B7793),
                ),
          ],
        ),
      ),
    );
  }
}
