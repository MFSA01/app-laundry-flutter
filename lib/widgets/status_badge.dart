import 'package:flutter/material.dart';

/// Lencana status transaksi.
///
/// Warna diambil dari [colorFor] sehingga aturan warna hanya ada di satu tempat
/// dan bisa dipakai ulang di layar mana pun.
class StatusBadge extends StatelessWidget {
  final String status;
  final EdgeInsetsGeometry padding;
  final double fontSize;

  const StatusBadge({
    super.key,
    required this.status,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    this.fontSize = 11,
  });

  /// Biru muda, biru, ungu, hijau, atau abu-abu sesuai status transaksi.
  static Color colorFor(String status) {
    switch (status) {
      case 'Diterima':
        return Colors.lightBlue;
      case 'Dicuci':
        return Colors.blue;
      case 'Disetrika':
        return Colors.deepPurple;
      case 'Siap Diambil':
        return Colors.green;
      case 'Selesai':
        return Colors.grey;
      case 'Lunas':
        return Colors.green;
      case 'DP':
        return Colors.orange;
      case 'Belum Bayar':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = colorFor(status);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
