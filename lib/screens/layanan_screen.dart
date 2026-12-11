import 'package:flutter/material.dart';

import '../models/layanan.dart';
import '../widgets/layanan_card.dart';

class LayananScreen extends StatelessWidget {
  const LayananScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Layanan Laundry',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: daftarLayanan.length,
                  itemBuilder: (context, index) {
                    final layanan = daftarLayanan[index];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: LayananCard(
                        nama: layanan.nama,
                        harga: layanan.hargaLabel,
                        icon: layanan.icon,
                        onTap: () {
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Detail ${layanan.nama} belum tersedia.',
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
