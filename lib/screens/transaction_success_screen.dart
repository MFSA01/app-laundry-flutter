import 'package:flutter/material.dart';

import '../models/transaksi.dart';
import '../utils/currency_formatter.dart';
import '../widgets/status_badge.dart';

class TransactionSuccessScreen extends StatelessWidget {
  final Transaksi transaksi;

  const TransactionSuccessScreen({super.key, required this.transaksi});

  void _kembaliKeDashboard(BuildContext context) {
    Navigator.of(
      context,
    ).popUntil((route) => route.settings.name == '/dashboard' || route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transaksi Berhasil')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle_rounded,
                        size: 72,
                        color: Colors.green,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Transaksi Berhasil',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Transaksi laundry telah tersimpan.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Colors.black12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _baris('Invoice', transaksi.invoice),
                          if (transaksi.namaPelanggan.isNotEmpty)
                            _baris('Pelanggan', transaksi.namaPelanggan),
                          const Divider(),
                          _baris('Total', formatRupiah(transaksi.total)),
                          _baris('Dibayar', formatRupiah(transaksi.dibayar)),
                          _baris('Sisa Tagihan', formatRupiah(transaksi.sisa)),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Status Pembayaran'),
                                const SizedBox(width: 12),
                                StatusBadge(status: transaksi.statusPembayaran),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    key: const Key('kembali-ke-dashboard-button'),
                    onPressed: () => _kembaliKeDashboard(context),
                    icon: const Icon(Icons.dashboard_outlined),
                    label: const Text('Kembali ke Dashboard'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _baris(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
