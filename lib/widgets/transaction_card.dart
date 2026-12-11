import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'status_badge.dart';

class TransactionCard extends StatelessWidget {
  final String invoice;
  final String pelanggan;
  final String estimasi;
  final String status;

  const TransactionCard({
    super.key,
    required this.invoice,
    required this.pelanggan,
    required this.estimasi,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.local_laundry_service,
              color: AppTheme.primary,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  invoice,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(pelanggan),
                Text(
                  'Estimasi: $estimasi',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),

          StatusBadge(status: status),
        ],
      ),
    );
  }
}
