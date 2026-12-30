import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pelanggan.dart';
import '../providers/auth_provider.dart';
import '../providers/transaction_provider.dart';
import '../services/transaction_service.dart';
import '../theme/app_theme.dart';
import 'customer_management_screen.dart';
import 'finance_screen.dart';
import 'user_management_screen.dart';
import 'customer_screen.dart';
import 'owner_dashboard.dart';
import 'profile_screen.dart';
import 'service_management_screen.dart';
import 'staff_dashboard.dart';
import 'transaction_list_screen.dart';
import 'transaction_screen.dart';

class DashboardScreen extends StatefulWidget {
  final String role;
  final String? nama;
  final TransactionService? transactionService;

  const DashboardScreen({
    super.key,
    required this.role,
    this.nama,
    this.transactionService,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedIndex = 0;

  Future<void> transaksiBaru() async {
    final pelanggan = await Navigator.push<Pelanggan>(
      context,
      MaterialPageRoute(builder: (context) => const CustomerScreen()),
    );

    if (!mounted || pelanggan == null) {
      return;
    }

    final provider = context.read<TransactionProvider>();

    provider.reset();
    provider.pilihPelanggan(pelanggan);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TransactionScreen(pelanggan: pelanggan),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOwner =
        context.watch<AuthProvider?>()?.isOwner ?? (widget.role == 'Owner');

    final List<Widget> pages = [
      isOwner
          ? OwnerDashboard(
              nama: widget.nama ?? widget.role,
              onTransaksiBaru: transaksiBaru,
            )
          : StaffDashboard(
              nama: widget.nama ?? widget.role,
              onTransaksiBaru: transaksiBaru,
            ),
      selectedIndex == 1
          ? TransactionListScreen(service: widget.transactionService)
          : const SizedBox.shrink(),
      _MasterDataMenuPage(isOwner: isOwner),
      if (isOwner)
        selectedIndex == 3 ? const FinanceScreen() : const SizedBox.shrink(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: selectedIndex, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Transaksi',
          ),
          const NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Master',
          ),
          if (isOwner)
            const NavigationDestination(
              icon: Icon(Icons.bar_chart),
              label: 'Keuangan',
            ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class _MasterDataMenuPage extends StatelessWidget {
  const _MasterDataMenuPage({required this.isOwner});
  final bool isOwner;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Master Data',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          isOwner
              ? 'Kelola pelanggan, layanan, dan akun pengguna.'
              : 'Kelola data pelanggan laundry.',
          style: TextStyle(color: Colors.grey.shade700),
        ),
        const SizedBox(height: 20),
        _MasterMenuCard(
          icon: Icons.people_outline,
          title: 'Manajemen Pelanggan',
          subtitle: 'Tambah, edit, cari, dan hapus data pelanggan',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const CustomerManagementScreen(),
              ),
            );
          },
        ),
        if (isOwner) ...[
          const SizedBox(height: 12),
          _MasterMenuCard(
            icon: Icons.local_laundry_service_outlined,
            title: 'Master Layanan',
            subtitle: 'Kelola layanan, satuan, dan harga laundry',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ServiceManagementScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _MasterMenuCard(
            icon: Icons.manage_accounts_outlined,
            title: 'Manajemen Pengguna',
            subtitle: 'Buat akun dan atur status pengguna',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const UserManagementScreen()),
            ),
          ),
        ],
      ],
    );
  }
}

class _MasterMenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MasterMenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: Colors.blue.shade50,
          child: Icon(icon, color: AppTheme.primary),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
