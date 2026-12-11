import 'package:flutter/material.dart';

import 'owner_dashboard.dart';
import 'profile_screen.dart';
import 'staff_dashboard.dart';

class DashboardScreen extends StatefulWidget {
  final String role;

  const DashboardScreen({super.key, required this.role});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final bool isOwner = widget.role == 'Owner';

    final List<Widget> pages = [
      isOwner ? const OwnerDashboard() : const StaffDashboard(),
      const Center(child: Text('Halaman Transaksi')),
      const Center(child: Text('Halaman Stok')),
      isOwner
          ? const Center(child: Text('Halaman Keuangan'))
          : const ProfileScreen(),
    ];

    return Scaffold(
      body: SafeArea(child: IndexedStack(index: selectedIndex, children: pages)),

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
            icon: Icon(Icons.receipt_long),
            label: 'Transaksi',
          ),

          const NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            label: 'Stok',
          ),

          NavigationDestination(
            icon: Icon(isOwner ? Icons.bar_chart : Icons.person_outline),
            label: isOwner ? 'Keuangan' : 'Profil',
          ),
        ],
      ),
    );
  }
}
