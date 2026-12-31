import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/transaksi.dart';
import '../services/api_service.dart';
import '../services/transaction_service.dart';
import '../widgets/api_error_widget.dart';
import '../widgets/transaction_card.dart';
import 'pelunasan_screen.dart';
import 'transaction_detail_screen.dart';

class TransactionListScreen extends StatefulWidget {
  final TransactionService? service;

  const TransactionListScreen({super.key, this.service});

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  late final TransactionService _service;
  late Future<List<Transaksi>> _futureTransaksi;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? context.read<TransactionService>();
    _futureTransaksi = _service.getTransaksi();
  }

  Future<void> refreshData() async {
    final future = _service.getTransaksi();

    setState(() {
      _futureTransaksi = future;
    });

    try {
      await future;
    } catch (_) {
      // Error ditampilkan oleh FutureBuilder.
    }
  }

  String _pesanError(Object error) {
    if (error is ApiException) {
      return error.message;
    }

    return 'Gagal mengambil riwayat transaksi';
  }

  Future<void> _bukaPelunasan(Transaksi transaksi) async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            PelunasanScreen(transaksi: transaksi, service: _service),
      ),
    );

    if (!mounted || berhasil != true) return;

    await refreshData();
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Pembayaran berhasil disimpan'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () {
              refreshData();
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Transaksi>>(
        future: _futureTransaksi,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return ApiErrorWidget(
              message: _pesanError(snapshot.error!),
              onRetry: () {
                refreshData();
              },
            );
          }

          final daftar = snapshot.data ?? [];

          if (daftar.isEmpty) {
            return RefreshIndicator(
              onRefresh: refreshData,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(
                    height: 320,
                    child: Center(child: Text('Belum ada riwayat transaksi')),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: refreshData,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: daftar.length,
              separatorBuilder: (_, _) {
                return const SizedBox(height: 10);
              },
              itemBuilder: (context, index) {
                final transaksi = daftar[index];

                return TransactionCard(
                  key: ValueKey(transaksi.id),
                  invoice: transaksi.invoice,
                  pelanggan: transaksi.namaPelanggan,
                  total: transaksi.total,
                  status: transaksi.statusLaundry,
                  statusPembayaran: transaksi.statusPembayaran,
                  dibayar: transaksi.dibayar,
                  sisa: transaksi.sisa,
                  onTap: () async {
                    final changed = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TransactionDetailScreen(
                          id: transaksi.id,
                          service: _service,
                        ),
                      ),
                    );
                    if (mounted && changed == true) await refreshData();
                  },
                  onBayar: transaksi.sisa > 0
                      ? () => _bukaPelunasan(transaksi)
                      : null,
                );
              },
            ),
          );
        },
      ),
    );
  }
}
