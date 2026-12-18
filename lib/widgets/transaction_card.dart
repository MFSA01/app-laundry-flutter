import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';
import 'status_badge.dart';

class TransactionCard extends StatelessWidget {
  final String invoice;
  final String pelanggan;
  final String? estimasi;
  final int? total;
  final String status;
  final String? statusPembayaran;
  final int? dibayar;
  final int? sisa;
  final VoidCallback? onBayar;
  final VoidCallback? onTap;

  const TransactionCard({
    super.key,
    required this.invoice,
    required this.pelanggan,
    this.estimasi,
    this.total,
    required this.status,
    this.statusPembayaran,
    this.dibayar,
    this.sisa,
    this.onBayar,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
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
                      if (estimasi != null)
                        Text(
                          'Estimasi: $estimasi',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      if (total != null)
                        Text(
                          formatRupiah(total!),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primary,
                          ),
                        ),
                    ],
                  ),
                ),
                StatusBadge(status: status),
              ],
            ),
            if (statusPembayaran != null) ...[
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (dibayar != null)
                          Text(
                            'Dibayar: ${formatRupiah(dibayar!)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        Text(
                          'Sisa Tagihan: ${formatRupiah(sisa ?? 0)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(
                    status: statusPembayaran!,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    fontSize: 10,
                  ),
                ],
              ),
              if (onBayar != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: onBayar,
                    icon: const Icon(Icons.payments_outlined, size: 18),
                    label: const Text('Bayar Sisa'),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
