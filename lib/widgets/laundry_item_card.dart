import 'package:flutter/material.dart';

import '../models/item_laundry.dart';
import '../utils/currency_formatter.dart';

class LaundryItemCard extends StatelessWidget {
  final ItemLaundry item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const LaundryItemCard({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final jumlahText = item.jumlah
        .toString()
        .replaceFirst(RegExp(r'\.0$'), '')
        .replaceAll('.', ',');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircleAvatar(child: Icon(Icons.local_laundry_service)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.layanan.nama,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(item.durasi),
                  Text(
                    '$jumlahText '
                    '${item.layanan.satuan} × '
                    '${formatRupiah(item.harga)}',
                  ),
                  if (item.catatan != null)
                    Text(
                      item.catatan!,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  const SizedBox(height: 6),
                  Text(
                    formatRupiah(item.subtotal),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
