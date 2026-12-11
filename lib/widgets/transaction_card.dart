import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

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

  Color get statusColor {
    switch (status) {
      case 'Dicuci':
        return Colors.blue;

      case 'Disetrika':
        return Colors.deepPurple;

      case 'Siap Diambil':
        return Colors.green;

      default:
        return Colors.orange;
    }
  }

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

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withAlpha(25),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: statusColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
