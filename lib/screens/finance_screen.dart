import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/api_config.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';
import '../widgets/api_view.dart';

class FinanceScreen extends StatelessWidget {
  const FinanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!context.watch<AuthProvider>().isOwner) {
      return const Center(child: Text('Akses ditolak'));
    }
    final api = context.read<ApiService>();
    return ApiView<Map<String, dynamic>>(
      load: () async => await api.request('GET', ApiConfig.laporan),
      builder: (data) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Laporan Keuangan',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text('Seluruh periode • ${data['transaksi']} transaksi'),
          const SizedBox(height: 20),
          for (final item in const [
            ('Pembayaran diterima', 'pemasukan', Icons.payments_outlined),
            ('Total tagihan', 'tagihan', Icons.receipt_long_outlined),
            ('Sisa piutang', 'piutang', Icons.pending_actions_outlined),
          ])
            Card(
              color: Colors.white,
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Icon(item.$3, color: AppTheme.primary),
                title: Text(item.$1),
                subtitle: Text(
                  formatRupiah(data[item.$2]),
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
