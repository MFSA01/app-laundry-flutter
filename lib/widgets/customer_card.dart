import 'package:flutter/material.dart';

import '../models/pelanggan.dart';
import '../theme/app_theme.dart';

class CustomerCard extends StatelessWidget {
  final Pelanggan pelanggan;
  final VoidCallback onTap;
  final Widget? trailing;

  const CustomerCard({
    super.key,
    required this.pelanggan,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,

      elevation: 0,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppTheme.border),
      ),

      child: ListTile(
        contentPadding: const EdgeInsets.all(12),

        leading: CircleAvatar(
          radius: 26,
          backgroundColor: Colors.blue.shade50,
          child: const Icon(Icons.person, color: AppTheme.primary),
        ),

        title: Text(
          pelanggan.nama,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(pelanggan.kontak),

        trailing: trailing ?? const Icon(Icons.chevron_right),

        onTap: onTap,
      ),
    );
  }
}
