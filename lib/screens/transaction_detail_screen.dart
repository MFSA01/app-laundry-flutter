import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/transaksi.dart';
import '../services/api_service.dart';
import '../services/transaction_service.dart';
import '../utils/currency_formatter.dart';
import '../widgets/api_view.dart';
import 'pelunasan_screen.dart';

class TransactionDetailScreen extends StatefulWidget {
  const TransactionDetailScreen({
    super.key,
    required this.id,
    required this.service,
  });
  final String id;
  final TransactionService service;

  @override
  State<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  static const _next = {
    'Diterima': ['Dicuci'],
    'Dicuci': ['Disetrika', 'Siap Diambil'],
    'Disetrika': ['Siap Diambil'],
    'Siap Diambil': ['Selesai'],
  };
  int _revision = 0;
  bool _busy = false;

  Future<void> _run(
    Future<void> Function() action, {
    bool reload = true,
  }) async {
    setState(() => _busy = true);
    try {
      await action();
      if (reload) _revision++;
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is ApiException
                  ? error.message
                  : 'Operasi gagal. Coba kembali.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  List<String> _nota(Transaksi t, Map<String, dynamic> data) => [
    t.invoice,
    'Pelanggan: ${t.namaPelanggan}',
    'Tanggal: ${data['tanggal_masuk']}',
    'Estimasi: ${data['estimasi_selesai']}',
    '',
    for (final item in data['items'] as List)
      "${item['nama_layanan']} (${item['durasi']}) - ${item['jumlah']} ${item['satuan']} x ${formatRupiah(item['harga'])} = ${formatRupiah(item['subtotal'])}",
    '',
    'Subtotal: ${formatRupiah(t.subtotal)}',
    'Diskon: ${formatRupiah(t.diskon)}',
    'Total: ${formatRupiah(t.total)}',
    'Dibayar: ${formatRupiah(t.dibayar)}',
    'Sisa: ${formatRupiah(t.sisa)}',
    'Status pembayaran: ${t.statusPembayaran}',
  ];

  Future<void> _cetak(Transaksi t, List<String> lines) async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        build: (_) => [
          pw.Header(level: 0, text: 'Nota SmartLaundry'),
          for (final line in lines)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 5),
              child: pw.Text(line),
            ),
        ],
      ),
    );
    await Printing.layoutPdf(
      name: '${t.invoice}.pdf',
      onLayout: (_) => doc.save(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_busy) Navigator.pop(context, _revision > 0);
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Detail Transaksi')),
        body: ApiView<Map<String, dynamic>>(
          key: ValueKey(_revision),
          load: () => widget.service.getDetail(widget.id),
          builder: (data) {
            final t = Transaksi.fromJson(data);
            final nota = _nota(t, data);
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Nota SmartLaundry',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                for (final line in nota)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(line),
                  ),
                const Divider(),
                Text('Status laundry: ${t.statusLaundry}'),
                if (_next[t.statusLaundry] case final options?)
                  PopupMenuButton<String>(
                    enabled: !_busy,
                    onSelected: (status) =>
                        _run(() => widget.service.updateStatus(t.id, status)),
                    itemBuilder: (_) => [
                      for (final status in options)
                        PopupMenuItem(value: status, child: Text(status)),
                    ],
                    child: const ListTile(
                      leading: Icon(Icons.edit),
                      title: Text('Ubah status laundry'),
                    ),
                  ),
                for (final entry in data['riwayat_status'] as List)
                  ListTile(
                    title: Text(
                      "${entry['status_awal']} ? ${entry['status_baru']}",
                    ),
                    subtitle: Text("${entry['created_at']} ? ${entry['nama']}"),
                  ),
                const Divider(),
                const Text('Riwayat pembayaran'),
                for (final payment in data['pembayaran'] as List)
                  ListTile(
                    title: Text(
                      "${payment['metode']} ? ${formatRupiah(payment['nominal'])}",
                    ),
                    subtitle: Text(payment['tanggal_bayar']),
                  ),
                if (t.sisa > 0)
                  FilledButton(
                    onPressed: _busy
                        ? null
                        : () async {
                            final paid = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PelunasanScreen(
                                  transaksi: t,
                                  service: widget.service,
                                ),
                              ),
                            );
                            if (mounted && paid == true) {
                              setState(() => _revision++);
                            }
                          },
                    child: const Text('Bayar Sisa'),
                  ),
                OutlinedButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _run(() => _cetak(t, nota), reload: false),
                  icon: const Icon(Icons.print),
                  label: const Text('Cetak Nota PDF'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
