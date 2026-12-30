import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/layanan.dart';
import '../providers/auth_provider.dart';
import '../providers/service_provider.dart';
import '../services/api_service.dart';

class ServiceFormScreen extends StatefulWidget {
  final Layanan? layananAwal;

  const ServiceFormScreen({super.key, this.layananAwal});

  @override
  State<ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends State<ServiceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _regulerController = TextEditingController();
  final _expressController = TextEditingController();

  String _satuan = 'kg';
  bool _isSaving = false;

  bool get _modeEdit => widget.layananAwal != null;

  @override
  void initState() {
    super.initState();

    final awal = widget.layananAwal;
    if (awal != null) {
      _namaController.text = awal.nama;
      _satuan = awal.satuan == 'pcs' ? 'pcs' : 'kg';
      _regulerController.text = awal.hargaReguler.toString();
      _expressController.text = awal.hargaExpress.toString();
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _regulerController.dispose();
    _expressController.dispose();

    super.dispose();
  }

  String _pesanError(Object error) {
    if (error is ApiException) {
      return error.message;
    }

    return 'Gagal menyimpan data layanan';
  }

  String? _validasiNama(String? value) {
    final nama = value?.trim() ?? '';

    if (nama.isEmpty) {
      return 'Nama layanan wajib diisi';
    }

    if (nama.length > 100) {
      return 'Nama layanan maksimal 100 karakter';
    }

    return null;
  }

  String? _validasiHarga(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }

    final harga = int.tryParse(value.trim());

    if (harga == null || harga <= 0) {
      return '$label harus lebih dari 0';
    }

    return null;
  }

  Future<void> _simpan() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final provider = context.read<ServiceProvider>();
    final nama = _namaController.text.trim();
    final reguler = int.parse(_regulerController.text.trim());
    final express = int.parse(_expressController.text.trim());
    var berhasil = false;

    try {
      final Layanan hasil;

      if (_modeEdit) {
        hasil = await provider.ubahLayanan(
          Layanan(
            id: widget.layananAwal!.id,
            nama: nama,
            satuan: _satuan,
            hargaReguler: reguler,
            hargaExpress: express,
          ),
        );
      } else {
        hasil = await provider.tambahLayanan(
          Layanan(
            id: '',
            nama: nama,
            satuan: _satuan,
            hargaReguler: reguler,
            hargaExpress: express,
          ),
        );
      }

      berhasil = true;

      if (!mounted) return;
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

  @override
  Widget build(BuildContext context) {
    if (context.watch<AuthProvider?>()?.isOwner == false) {
      return const Scaffold(body: Center(child: Text('Akses ditolak')));
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_modeEdit ? 'Edit Layanan' : 'Tambah Layanan'),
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
                  'Nama layanan',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _namaController,
                  enabled: !_isSaving,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [LengthLimitingTextInputFormatter(100)],
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Cuci Setrika',
                    prefixIcon: Icon(Icons.local_laundry_service_outlined),
                  ),
                  validator: _validasiNama,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Satuan',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'kg',
                        label: Text('kg'),
                        icon: Icon(Icons.scale_outlined),
                      ),
                      ButtonSegment(
                        value: 'pcs',
                        label: Text('pcs'),
                        icon: Icon(Icons.checkroom_outlined),
                      ),
                    ],
                    selected: {_satuan},
                    showSelectedIcon: false,
                    onSelectionChanged: _isSaving
                        ? null
                        : (value) {
                            setState(() {
                              _satuan = value.first;
                            });
                          },
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Harga Reguler (Rp)',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _regulerController,
                  enabled: !_isSaving,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  decoration: const InputDecoration(
                    hintText: '8000',
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                  validator: (value) => _validasiHarga(value, 'Harga reguler'),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Harga Express (Rp)',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _expressController,
                  enabled: !_isSaving,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  decoration: const InputDecoration(
                    hintText: '12000',
                    prefixIcon: Icon(Icons.bolt_outlined),
                  ),
                  validator: (value) => _validasiHarga(value, 'Harga express'),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Harga reguler dan express wajib lebih dari 0. '
                          'Perubahan tarif tidak mengubah riwayat transaksi lama.',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _simpan,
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
                            _modeEdit ? 'Simpan Perubahan' : 'Simpan Layanan',
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: _isSaving ? null : () => Navigator.pop(context),
                    child: const Text('Batal'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
