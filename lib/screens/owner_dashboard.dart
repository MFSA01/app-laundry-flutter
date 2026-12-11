import 'package:flutter/material.dart';

import '../widgets/dashboard_header.dart';
import '../widgets/summary_card.dart';

class OwnerDashboard extends StatelessWidget {
  const OwnerDashboard({super.key});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const DashboardHeader(nama: 'Owner', role: 'Owner'),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ringkasan Hari Ini',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                LayoutBuilder(
                  builder: (context, constraints) {
                    return GridView.count(
                      shrinkWrap: true,

                      physics: const NeverScrollableScrollPhysics(),

                      crossAxisCount: constraints.maxWidth >= 600 ? 4 : 2,

                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      mainAxisExtent: 110,

                      children: const [
                        SummaryCard(
                          title: 'Pemasukan',
                          value: 'Rp850.000',
                          icon: Icons.payments,
                          color: Colors.blue,
                        ),

                        SummaryCard(
                          title: 'Pengeluaran',
                          value: 'Rp240.000',
                          icon: Icons.trending_up,
                          color: Colors.red,
                        ),

                        SummaryCard(
                          title: 'Laba Bersih',
                          value: 'Rp610.000',
                          icon: Icons.bar_chart,
                          color: Colors.green,
                        ),

                        SummaryCard(
                          title: 'Transaksi Aktif',

                          value: '18',
                          icon: Icons.receipt_long,
                          color: Colors.deepPurple,
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 20),

                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: SizedBox(
                      height: 130,
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tren Pemasukan',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,

                              fontSize: 18,
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: Icon(
                                Icons.show_chart,

                                size: 64,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.warning_amber, color: Colors.orange, size: 30),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Deterjen hampir habis',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text('Sisa stok: 2 kg. Segera restok.'),
                          ],
                        ),
                      ),
                    ],
                  ),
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
