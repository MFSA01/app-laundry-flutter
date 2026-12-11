import 'package:flutter/material.dart';

import '../widgets/dashboard_header.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_card.dart';

class StaffDashboard extends StatelessWidget {
  const StaffDashboard({super.key});
  static const List<Map<String, String>> transaksi = [
    {
      'invoice': 'INV-001247',
      'pelanggan': 'Nadia Putri',
      'estimasi': '17.00',
      'status': 'Dicuci',
    },
    {
      'invoice': 'INV-001246',
      'pelanggan': 'Budi Santoso',
      'estimasi': '18.00',
      'status': 'Disetrika',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const DashboardHeader(nama: 'Siti', role: 'Staff'),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const SizedBox(
                  height: 100,
                  child: Row(
                    children: [
                      Expanded(
                        child: SummaryCard(
                          title: 'Order Masuk',

                          value: '12',
                          icon: Icons.assignment,
                          color: Colors.blue,
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: SummaryCard(
                          title: 'Siap Diambil',

                          value: '4',
                          icon: Icons.shopping_bag,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                const Text(
                  'Deadline Hari Ini',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),

                  itemCount: transaksi.length,

                  separatorBuilder: (context, index) {
                    return const SizedBox(height: 10);
                  },

                  itemBuilder: (context, index) {
                    final item = transaksi[index];

                    return TransactionCard(
                      invoice: item['invoice'] ?? '-',
                      pelanggan: item['pelanggan'] ?? '-',
                      estimasi: item['estimasi'] ?? '-',
                      status: item['status'] ?? '-',
                    );
                  },
                ),
                const SizedBox(height: 24),

                const Text(
                  'Siap Diambil',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                const TransactionCard(
                  invoice: 'INV-001240',
                  pelanggan: 'Siti Amelia',
                  estimasi: '-',
                  status: 'Siap Diambil',
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Fitur transaksi akan dikembangkan'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Transaksi Baru'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
