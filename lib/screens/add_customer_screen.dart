import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/pelanggan.dart';
import '../providers/customer_provider.dart';
import '../services/api_service.dart';

class AddCustomerScreen extends StatefulWidget {
  final Pelanggan? pelangganAwal;

  const AddCustomerScreen({super.key, this.pelangganAwal});

  @override
  State<AddCustomerScreen> createState() => _AddCustomerScreenState();
}

class _AddCustomerScreenState extends State<AddCustomerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _alamatController = TextEditingController();

  bool _bolehKeluar = false;
  bool _isSaving = false;

  bool get _modeEdit => widget.pelangganAwal != null;

  bool get _adaDataTerisi {
    final awal = widget.pelangganAwal;

    if (awal != null) {
      return _namaController.text.trim() != awal.nama ||
          _whatsappController.text.trim() != awal.nomorWhatsApp ||
          _alamatController.text.trim() != (awal.alamat ?? '');
    }

    return _namaController.text.trim().isNotEmpty ||
        _whatsappController.text.trim().isNotEmpty ||
        _alamatController.text.trim().isNotEmpty;
  }

  @override
  void initState() {
    super.initState();

    final awal = widget.pelangganAwal;
    if (awal != null) {
      _namaController.text = awal.nama;
      _whatsappController.text = awal.nomorWhatsApp;
      _alamatController.text = awal.alamat ?? '';
    }
  }

  String _pesanError(Object error) {
    if (error is ApiException) {
      return error.message;
    }

    return 'Gagal menyimpan data pelanggan';
  }

  Future<void> simpanPelanggan() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final provider = context.read<CustomerProvider>();
    final alamat = _alamatController.text.trim();
    final nama = _namaController.text.trim();
    final nomor = _whatsappController.text.trim();
    var berhasil = false;

    try {
      late final Pelanggan hasil;

      if (_modeEdit) {
        hasil = await provider.ubahPelanggan(
          Pelanggan(
            id: widget.pelangganAwal!.id,
            nama: nama,
            nomorWhatsApp: nomor,
            alamat: alamat.isEmpty ? null : alamat,
          ),
        );
      } else {
        hasil = await provider.tambahPelanggan(
          Pelanggan(
            id: '',
            nama: nama,
            nomorWhatsApp: nomor,
            alamat: alamat.isEmpty ? null : alamat,
          ),
        );
      }

      berhasil = true;

      if (!mounted) return;
      setState(() {
        _bolehKeluar = true;
      });
      Navigator.pop(context, hasil);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(_pesanError(e)),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } finally {
      if (mounted && !berhasil) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<bool> _konfirmasiBatal() async {
    final hasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Batalkan pengisian?'),
          content: Text(
            _modeEdit
                ? 'Perubahan data pelanggan belum disimpan.'
                : 'Data pelanggan yang telah dimasukkan belum disimpan.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Lanjut Mengisi'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Batalkan'),
            ),
          ],
        );
      },
    );

    return hasil ?? false;
  }

  Future<void> _lanjutKeluar() async {
    setState(() {
      _bolehKeluar = true;
    });

    await WidgetsBinding.instance.endOfFrame;

    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<void> _batalkanPengisian() async {
    if (_isSaving) return;

    if (!_adaDataTerisi) {
      Navigator.pop(context);
      return;
    }

    final batal = await _konfirmasiBatal();
    if (batal && mounted) {
      await _lanjutKeluar();
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _whatsappController.dispose();
    _alamatController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSaving && (_bolehKeluar || !_adaDataTerisi),
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || _isSaving) return;

        final batal = await _konfirmasiBatal();
        if (batal && mounted) {
          await _lanjutKeluar();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_modeEdit ? 'Edit Pelanggan' : 'Tambah Pelanggan'),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nama pelanggan',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _namaController,
                    enabled: !_isSaving,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [LengthLimitingTextInputFormatter(100)],
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Nama pelanggan',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama wajib diisi';
                      }

                      if (value.trim().length < 3) {
                        return 'Nama minimal 3 karakter';
                      }

                      if (value.trim().length > 100) {
                        return 'Nama maksimal 100 karakter';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Nomor WhatsApp',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _whatsappController,
                    enabled: !_isSaving,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() {}),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(15),
                    ],
                    decoration: const InputDecoration(
                      hintText: '081234567890',
                      prefixIcon: Icon(Icons.phone),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Nomor WhatsApp wajib diisi';
                      }

                      if (!RegExp(r'^\d{10,15}$').hasMatch(value)) {
                        return 'Nomor harus 10–15 digit';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Alamat (Opsional)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _alamatController,
                    enabled: !_isSaving,
                    keyboardType: TextInputType.multiline,
                    maxLines: 4,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Masukkan alamat pelanggan',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: Colors.blue),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _modeEdit
                                ? 'Perubahan data pelanggan akan disimpan ke database.'
                                : 'Data pelanggan akan digunakan '
                                      'untuk transaksi laundry.',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : simpanPelanggan,
                      child: _isSaving
                          ? const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Text('Menyimpan...'),
                              ],
                            )
                          : Text(
                              _modeEdit
                                  ? 'Simpan Perubahan'
                                  : 'Gunakan Pelanggan',
                            ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: _isSaving ? null : _batalkanPengisian,
                      child: const Text('Batal'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
