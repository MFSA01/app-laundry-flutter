import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/transaction_provider.dart';
import '../services/api_service.dart';
import '../services/transaction_service.dart';
import '../utils/currency_formatter.dart';
import '../utils/payment_calculator.dart';
import 'transaction_success_screen.dart';

class PaymentScreen extends StatefulWidget {
  final TransactionService? service;

  const PaymentScreen({super.key, this.service});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _diskonController = TextEditingController();
  final _dpController = TextEditingController();
  final _diterimaController = TextEditingController();

  String _jenisPembayaran = 'Lunas';
  String _metodePembayaran = 'Tunai';
  bool _isSaving = false;
  bool _hasilBelumPasti = false;
  String? _errorMessage;

  @override
  void dispose() {
    _diskonController.dispose();
    _dpController.dispose();
    _diterimaController.dispose();
    super.dispose();
  }

  int _parse(TextEditingController controller) {
    return int.tryParse(controller.text.trim()) ?? 0;
  }

  int _totalDari(int subtotal, int diskon) {
    if (diskon >= subtotal) return 0;
    return PaymentCalculator.total(subtotal, diskon);
  }

  int _nominalUntuk(int total) {
    switch (_jenisPembayaran) {
      case 'Lunas':
        return total;
      case 'Bayar Nanti':
        return 0;
      default:
        final dp = _parse(_dpController);
        if (dp > total) return total;
        return dp;
    }
  }

  String _statusPembayaran(int total, int nominal) {
    if (nominal <= 0) {
      return total == 0 ? 'Lunas' : 'Belum Bayar';
    }

    if (nominal >= total) {
      return 'Lunas';
    }

    return 'DP';
  }

  String? _validasi(
    TransactionProvider transaksi,
    int subtotal,
    int total,
    int nominal,
  ) {
    if (transaksi.pelanggan == null) {
      return 'Pelanggan belum dipilih.';
    }

    if (transaksi.isEmpty) {
      return 'Belum ada item laundry.';
    }

    if (transaksi.estimasiSelesai == null) {
      return 'Pilih estimasi selesai terlebih dahulu.';
    }

    final diskon = _parse(_diskonController);
    if (diskon > subtotal) {
      return 'Diskon tidak boleh melebihi subtotal.';
    }

    if (_jenisPembayaran == 'Lunas' && nominal != total) {
      return 'Nominal Lunas harus sama dengan total tagihan.';
    }

    if (_jenisPembayaran == 'DP') {
      final dp = _parse(_dpController);
      if (dp <= 0) {
        return 'Nominal DP harus lebih dari 0.';
      }

      if (dp >= total) {
        return 'Nominal DP harus kurang dari total tagihan.';
      }
    }

    if (_jenisPembayaran == 'Bayar Nanti' && total <= 0) {
      return 'Total tagihan Rp0 tidak dapat disimpan sebagai Bayar Nanti.';
    }

    if (nominal > 0) {
      if (_diterimaController.text.trim().isEmpty) {
        return 'Uang diterima wajib diisi.';
      }

      if (_parse(_diterimaController) < nominal) {
        return 'Uang diterima kurang dari nominal pembayaran.';
      }
    }

    return null;
  }

  Future<void> _simpan(TransactionProvider transaksi) async {
    if (_isSaving || _hasilBelumPasti) return;

    final subtotal = transaksi.subtotal;
    final diskon = _parse(_diskonController);
    final total = _totalDari(subtotal, diskon);
    final nominal = _nominalUntuk(total);
    final pesanValidasi = _validasi(transaksi, subtotal, total, nominal);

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
      final payload = transaksi.buatPayloadTransaksi(
        diskon: diskon,
        jenisPembayaran: _jenisPembayaran,
        metode: _metodePembayaran,
        nominal: nominal,
      );
      final hasil = await service.simpanTransaksi(payload);

      if (!mounted) return;
      sukses = true;
      transaksi.reset();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => TransactionSuccessScreen(transaksi: hasil),
        ),
        (route) => route.settings.name == '/dashboard' || route.isFirst,
      );
    } on ApiException catch (e) {
      if (!mounted) return;

      final duplikatRequest = e.message.contains('sudah pernah diproses');
      final belumPasti =
          e.statusCode == 0 || e.statusCode >= 500 || duplikatRequest;

      setState(() {
        _hasilBelumPasti = belumPasti;
        _errorMessage = (e.statusCode == 0 || e.statusCode >= 500)
            ? 'Koneksi ke server terputus. Transaksi mungkin sudah tersimpan. '
                  'Periksa Riwayat Transaksi sebelum mencoba lagi.'
            : (duplikatRequest
                  ? 'Transaksi ini sudah pernah dikirim. '
                        'Periksa Riwayat Transaksi untuk memastikan.'
                  : e.message);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal menyimpan transaksi. Silakan coba lagi.';
      });
    } finally {
      if (mounted && !sukses) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _pilihJenis(Set<String> value) {
    setState(() {
      _jenisPembayaran = value.first;
      _errorMessage = null;
    });
  }

  void _pilihMetode(Set<String> value) {
    setState(() {
      _metodePembayaran = value.first;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final transaksi = context.watch<TransactionProvider>();
    final subtotal = transaksi.subtotal;
    final diskon = _parse(_diskonController);
    final total = _totalDari(subtotal, diskon);
    final nominal = _nominalUntuk(total);
    final diterima = _parse(_diterimaController);
    final kembalian = nominal > 0 && diterima > nominal
        ? PaymentCalculator.kembalian(diterima, nominal)
        : 0;
    final sisa = total - nominal < 0 ? 0 : total - nominal;
    final status = _statusPembayaran(total, nominal);
    final uangKurang =
        nominal > 0 &&
        _diterimaController.text.trim().isNotEmpty &&
        diterima < nominal;
    final dpTidakValid =
        _jenisPembayaran == 'DP' &&
        _dpController.text.trim().isNotEmpty &&
        (nominal <= 0 || nominal >= total);
    final terkunci = _isSaving || _hasilBelumPasti;
    final labelTombol = _isSaving
        ? 'Menyimpan...'
        : (_jenisPembayaran == 'Bayar Nanti'
              ? 'Simpan Transaksi'
              : 'Bayar & Simpan');

    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              elevation: 0,
              color: Colors.blue.shade50,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.person, color: Colors.blue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            transaksi.pelanggan?.nama ?? 'Pelanggan',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${transaksi.jumlahItem} item laundry • '
                      'Subtotal ${formatRupiah(subtotal)}',
                    ),
                    if (transaksi.catatan.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Catatan: ${transaksi.catatan.trim()}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _diskonController,
              enabled: !terkunci,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Diskon (Rp)',
                hintText: '0',
                helperText: 'Kosongkan jika tidak ada diskon',
                prefixIcon: Icon(Icons.discount_outlined),
              ),
              onChanged: (_) {
                setState(() {
                  _errorMessage = null;
                });
              },
            ),
            if (diskon > subtotal)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'Diskon tidak boleh melebihi subtotal.',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            const SizedBox(height: 12),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: Colors.black12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Total Tagihan',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      formatRupiah(total),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Jenis Pembayaran',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'Lunas', label: Text('Lunas')),
                  ButtonSegment(value: 'DP', label: Text('DP')),
                  ButtonSegment(
                    value: 'Bayar Nanti',
                    label: Text('Bayar Nanti'),
                  ),
                ],
                selected: {_jenisPembayaran},
                showSelectedIcon: false,
                onSelectionChanged: terkunci ? null : _pilihJenis,
              ),
            ),
            if (_jenisPembayaran == 'DP') ...[
              const SizedBox(height: 16),
              TextField(
                controller: _dpController,
                enabled: !terkunci,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Nominal DP (Rp)',
                  hintText: 'Contoh: 10000',
                  prefixIcon: const Icon(Icons.payments_outlined),
                  errorText: dpTidakValid
                      ? 'Nominal DP harus lebih dari 0 dan kurang dari total tagihan.'
                      : null,
                ),
                onChanged: (_) {
                  setState(() {
                    _errorMessage = null;
                  });
                },
              ),
            ],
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
                selected: {_metodePembayaran},
                showSelectedIcon: false,
                onSelectionChanged: (terkunci || nominal <= 0)
                    ? null
                    : _pilihMetode,
              ),
            ),
            if (nominal > 0) ...[
              const SizedBox(height: 20),
              TextField(
                controller: _diterimaController,
                enabled: !terkunci,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Uang Diterima (Rp)',
                  hintText: 'Minimal ${formatRupiah(nominal)}',
                  prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
                  errorText: uangKurang
                      ? 'Uang diterima kurang dari nominal pembayaran.'
                      : null,
                ),
                onChanged: (_) {
                  setState(() {
                    _errorMessage = null;
                  });
                },
              ),
            ],
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: Colors.black12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _ringkasanRow('Nominal Pembayaran', formatRupiah(nominal)),
                    _ringkasanRow('Kembalian', formatRupiah(kembalian)),
                    _ringkasanRow('Sisa Tagihan', formatRupiah(sisa)),
                    _ringkasanRow('Status Pembayaran', status),
                  ],
                ),
              ),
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
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: ElevatedButton(
            key: const Key('simpan-transaksi-button'),
            onPressed: terkunci ? null : () => _simpan(transaksi),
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
                : Text(labelTombol),
          ),
        ),
      ),
    );
  }

  Widget _ringkasanRow(String label, String value) {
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
}
