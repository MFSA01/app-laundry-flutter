import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/transaction_provider.dart';
import '../utils/currency_formatter.dart';
import 'payment_simulation_screen.dart';

class PaymentPreviewScreen extends StatelessWidget {
  const PaymentPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final transaksi = context.watch<TransactionProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            transaksi.pelanggan?.nama ?? 'Pelanggan',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...transaksi.items.map((item) {
            return ListTile(
              title: Text(item.layanan.nama),
              subtitle: Text(item.durasi),
              trailing: Text(formatRupiah(item.subtotal)),
            );
          }),
          const Divider(),
          ListTile(
            title: const Text('Total Tagihan'),
            trailing: Text(
              formatRupiah(transaksi.subtotal),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                final subtotal = transaksi.subtotal > 0
                    ? transaksi.subtotal
                    : 43000;

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        PaymentSimulationScreen(subtotal: subtotal),
                  ),
                );
              },
              icon: const Icon(Icons.payments_outlined),
              label: const Text('Simulasi Pembayaran'),
            ),
          ),
        ],
      ),
    );
  }
}
