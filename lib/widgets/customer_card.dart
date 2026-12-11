import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Kartu ringkas satu pelanggan.
///
/// Dirancang sebagai satu baris di dalam daftar, sehingga bisa disusun
/// dengan [Divider] atau [ListView.separated] sesuai kebutuhan layar.
class CustomerCard extends StatelessWidget {
  final String nama;
  final String nomorWhatsApp;
  final String alamat;
  final VoidCallback? onTap;

  const CustomerCard({
    super.key,
    required this.nama,
    required this.nomorWhatsApp,
    required this.alamat,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: '$nama, $nomorWhatsApp, $alamat',
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                child: Icon(
                  Icons.person_outline,
                  color: AppTheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      nomorWhatsApp,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF7A86A0),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right,
                color: Color(0xFF9AA5BB),
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
