import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/layanan.dart';
import '../providers/auth_provider.dart';
import '../providers/service_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';
import '../widgets/api_error_widget.dart';
import 'service_form_screen.dart';

class ServiceManagementScreen extends StatefulWidget {
  const ServiceManagementScreen({super.key});

  @override
  State<ServiceManagementScreen> createState() =>
      _ServiceManagementScreenState();
}

class _ServiceManagementScreenState extends State<ServiceManagementScreen> {
  String _keyword = '';
  String? _prosesId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || context.read<AuthProvider?>()?.isOwner == false) return;
      context.read<ServiceProvider>().loadLayanan();
    });
  }

  String _pesanError(Object error) {
    if (error is ApiException) {
      return error.message;
    }

    return 'Terjadi kesalahan saat memproses data layanan';
  }

  void _tampilkanPesan(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating),
      );
  }

  Future<void> _bukaTambah() async {
    final hasil = await Navigator.push<Layanan>(
      context,
      MaterialPageRoute(builder: (context) => const ServiceFormScreen()),
    );

    if (!mounted || hasil == null) return;
    _tampilkanPesan('Layanan berhasil ditambahkan');
  }

  Future<void> _bukaEdit(Layanan layanan) async {
    final hasil = await Navigator.push<Layanan>(
      context,
      MaterialPageRoute(
        builder: (context) => ServiceFormScreen(layananAwal: layanan),
      ),
    );

    if (!mounted || hasil == null) return;
    _tampilkanPesan('Layanan berhasil diperbarui');
  }

  Future<void> _hapus(Layanan layanan) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Layanan'),
          content: Text(
            'Nonaktifkan layanan ${layanan.nama}? '
            'Layanan ini tidak akan tampil pada pilihan transaksi baru.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (!mounted || konfirmasi != true) return;

    setState(() {
      _prosesId = layanan.id;
    });

    try {
      await context.read<ServiceProvider>().hapusLayanan(layanan.id);
      _tampilkanPesan('Layanan berhasil dinonaktifkan');
    } catch (e) {
      _tampilkanPesan(_pesanError(e));
    } finally {
      if (mounted) {
        setState(() {
          _prosesId = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (context.watch<AuthProvider?>()?.isOwner == false) {
      return const Scaffold(body: Center(child: Text('Akses ditolak')));
    }
    final provider = context.watch<ServiceProvider>();
    final daftar = provider.cariLayanan(_keyword);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Master Layanan'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: provider.isLoading ? null : provider.loadLayanan,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Cari nama atau satuan layanan',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) {
                  setState(() {
                    _keyword = value;
                  });
                },
              ),
            ),
            Expanded(child: _buildContent(provider, daftar)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _bukaTambah,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Layanan'),
      ),
    );
  }

  Widget _buildContent(ServiceProvider provider, List<Layanan> daftar) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null) {
      return ApiErrorWidget(
        message: provider.errorMessage!,
        onRetry: provider.loadLayanan,
      );
    }

    if (daftar.isEmpty) {
      return RefreshIndicator(
        onRefresh: provider.loadLayanan,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: 360,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_laundry_service_outlined,
                      size: 56,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      provider.layanan.isEmpty
                          ? 'Belum ada layanan aktif'
                          : 'Layanan tidak ditemukan',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadLayanan,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        itemCount: daftar.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final layanan = daftar[index];
          final sedangDiproses = _prosesId == layanan.id;

          return Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: AppTheme.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.blue.shade50,
                    child: const Icon(
                      Icons.local_laundry_service,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          layanan.nama,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Satuan: ${layanan.satuan}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            Text(
                              'Reguler ${formatRupiah(layanan.hargaReguler)}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primary,
                              ),
                            ),
                            Text(
                              'Express ${formatRupiah(layanan.hargaExpress)}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  sedangDiproses
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : PopupMenuButton<String>(
                          tooltip: 'Aksi layanan',
                          icon: const Icon(Icons.more_vert),
                          onSelected: (aksi) {
                            if (aksi == 'edit') {
                              _bukaEdit(layanan);
                            } else if (aksi == 'hapus') {
                              _hapus(layanan);
                            }
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem<String>(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit_outlined),
                                  SizedBox(width: 8),
                                  Text('Edit'),
                                ],
                              ),
                            ),
                            PopupMenuItem<String>(
                              value: 'hapus',
                              child: Row(
                                children: [
                                  Icon(Icons.delete_outline),
                                  SizedBox(width: 8),
                                  Text('Hapus'),
                                ],
                              ),
                            ),
                          ],
                        ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
