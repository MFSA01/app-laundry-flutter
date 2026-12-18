import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/currency_formatter.dart';

/// Simulasi state pembayaran laundry (Latihan 3 Modul 10).
class PaymentSimulationScreen extends StatefulWidget {
  final int subtotal;

  const PaymentSimulationScreen({super.key, this.subtotal = 43000});

  @override
  State<PaymentSimulationScreen> createState() =>
      _PaymentSimulationScreenState();
}

class _PaymentSimulationScreenState extends State<PaymentSimulationScreen> {
  final _diskonController = TextEditingController(text: '3000');
  final _dpController = TextEditingController(text: '10000');
  final _diterimaController = TextEditingController(text: '20000');

  String _metode = 'DP';

  int _parse(TextEditingController controller) {
    return int.tryParse(controller.text.trim()) ?? 0;
  }

  int get _subtotal => widget.subtotal;

  int get _diskon => _parse(_diskonController).clamp(0, _subtotal);

  int get _total => (_subtotal - _diskon).clamp(0, _subtotal);

  int get _nominalPembayaran {
    switch (_metode) {
      case 'Lunas':
        return _total;
      case 'Bayar Nanti':
        return 0;
      default:
        return _parse(_dpController).clamp(0, _total);
    }
  }

  int get _uangDiterima => _parse(_diterimaController);

  int get _kembalian {
    if (_metode == 'Bayar Nanti') return 0;
    return _uangDiterima > _nominalPembayaran
        ? _uangDiterima - _nominalPembayaran
        : 0;
  }

  int get _sisaTagihan => (_total - _nominalPembayaran).clamp(0, _total);

  String get _status {
    if (_nominalPembayaran <= 0) return 'Belum Dibayar';
    if (_sisaTagihan == 0) return 'Lunas';
    return 'DP';
  }

  bool get _uangKurang {
    return _metode != 'Bayar Nanti' &&
        _nominalPembayaran > 0 &&
        _uangDiterima < _nominalPembayaran;
  }

  @override
  void dispose() {
    _diskonController.dispose();
    _dpController.dispose();
    _diterimaController.dispose();
    super.dispose();
  }

  Widget _hasilRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 12),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran SmartLaundry')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _hasilRow('Subtotal', formatRupiah(_subtotal)),
            const SizedBox(height: 8),
            TextField(
              controller: _diskonController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Diskon (Rp)',
                prefixIcon: Icon(Icons.discount_outlined),
              ),
              onChanged: (_) => setState(() {}),
            ),
            if (_parse(_diskonController) > _subtotal)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'Diskon tidak boleh melebihi subtotal.',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _hasilRow('Total Tagihan', formatRupiah(_total)),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Metode Pembayaran',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Lunas', label: Text('Lunas')),
                ButtonSegment(value: 'DP', label: Text('DP')),
                ButtonSegment(value: 'Bayar Nanti', label: Text('Bayar Nanti')),
              ],
              selected: {_metode},
              onSelectionChanged: (value) {
                setState(() {
                  _metode = value.first;
                });
              },
            ),
            const SizedBox(height: 16),
            if (_metode == 'DP') ...[
              TextField(
                controller: _dpController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Jumlah DP (Rp)',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
            ],
            if (_metode != 'Bayar Nanti') ...[
              TextField(
                controller: _diterimaController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Uang Diterima (Rp)',
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                ),
                onChanged: (_) => setState(() {}),
              ),
              if (_uangKurang)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text(
                    'Uang diterima kurang dari nominal pembayaran.',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 16),
            ],
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _hasilRow(
                      'Nominal Pembayaran',
                      formatRupiah(_nominalPembayaran),
                    ),
                    _hasilRow('Kembalian', formatRupiah(_kembalian)),
                    _hasilRow('Sisa Tagihan', formatRupiah(_sisaTagihan)),
                    _hasilRow('Status Pembayaran', _status),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
