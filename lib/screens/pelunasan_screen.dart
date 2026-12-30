import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';

import '../models/transaksi.dart';
import '../services/api_service.dart';
import '../services/transaction_service.dart';
import '../utils/currency_formatter.dart';

class PelunasanScreen extends StatefulWidget {
  final Transaksi transaksi;
  final TransactionService? service;

  const PelunasanScreen({super.key, required this.transaksi, this.service});

  @override
  State<PelunasanScreen> createState() => _PelunasanScreenState();
}

class _PelunasanScreenState extends State<PelunasanScreen> {
  late final TextEditingController _nominalController;

  String _metode = 'Tunai';
  bool _isSaving = false;
  bool _hasilBelumPasti = false;
  String? _errorMessage;

  int get _sisa => widget.transaksi.sisa;

  @override
  void initState() {
    super.initState();
    _nominalController = TextEditingController(
      text: _sisa > 0 ? _sisa.toString() : '',
    );
  }

  @override
  void dispose() {
    _nominalController.dispose();
    super.dispose();
  }

  int get _nominal => int.tryParse(_nominalController.text.trim()) ?? 0;

  String? _validasi() {
    if (_sisa <= 0) {
      return 'Transaksi ini sudah lunas.';
    }

    if (_nominal <= 0) {
      return 'Nominal pembayaran harus lebih dari 0.';
    }

    if (_nominal > _sisa) {
      return 'Nominal melebihi sisa tagihan (${formatRupiah(_sisa)}).';
    }

    return null;
  }

  Future<void> _simpan() async {
    if (_isSaving || _hasilBelumPasti) return;

    final pesanValidasi = _validasi();
    if (pesanValidasi != null) {
      setState(() {
        _errorMessage = pesanValidasi;
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final service = widget.service ?? context.read<TransactionService>();
    var sukses = false;

    try {
      await service.tambahPembayaran(
        transaksiId: widget.transaksi.id,
        metode: _metode,
        nominal: _nominal,
      );

      if (!mounted) return;
      sukses = true;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;

      final belumPasti = e.statusCode == 0 || e.statusCode >= 500;
      setState(() {
        _hasilBelumPasti = belumPasti;
        _errorMessage = belumPasti
            ? 'Koneksi ke server terputus. Pembayaran mungkin sudah tersimpan. '
                  'Periksa Riwayat Transaksi sebelum mencoba lagi.'
            : e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal menyimpan pembayaran. Silakan coba lagi.';
      });
    } finally {
      if (mounted && !sukses) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final terkunci = _isSaving || _hasilBelumPasti;
    final sudahLunas = _sisa <= 0;
    final transaksi = widget.transaksi;

    return Scaffold(
      appBar: AppBar(title: const Text('Pelunasan Transaksi')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: Colors.black12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaksi.invoice,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(transaksi.namaPelanggan),
                    const Divider(height: 24),
                    _baris('Total Tagihan', formatRupiah(transaksi.total)),
                    _baris('Sudah Dibayar', formatRupiah(transaksi.dibayar)),
                    _baris('Sisa Tagihan', formatRupiah(_sisa), tebal: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nominalController,
              enabled: !terkunci && !sudahLunas,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Nominal Pembayaran (Rp)',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              onChanged: (_) {
                setState(() {
                  _errorMessage = null;
                });
              },
            ),
            const SizedBox(height: 20),
            const Text(
              'Metode Pembayaran',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'Tunai', label: Text('Tunai')),
                  ButtonSegment(value: 'Transfer', label: Text('Transfer')),
                  ButtonSegment(value: 'QRIS', label: Text('QRIS')),
                ],
                selected: {_metode},
                showSelectedIcon: false,
                onSelectionChanged: (terkunci || sudahLunas)
                    ? null
                    : (value) {
                        setState(() {
                          _metode = value.first;
                          _errorMessage = null;
                        });
                      },
              ),
            ),
            const SizedBox(height: 16),
            Text(
              sudahLunas
                  ? 'Transaksi ini sudah lunas.'
                  : 'Pembayaran sebagian akan memperbarui status menjadi DP '
                        'sampai sisa tagihan lunas.',
              style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline, color: Colors.red.shade700),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(color: Colors.red.shade900),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              key: const Key('simpan-pembayaran-button'),
              onPressed: (terkunci || sudahLunas) ? null : _simpan,
              child: _isSaving
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 10),
                        Text('Menyimpan...'),
                      ],
                    )
                  : const Text('Simpan Pembayaran'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _baris(String label, String value, {bool tebal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 12),
          Text(
            value,
            style: TextStyle(
              fontWeight: tebal ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
