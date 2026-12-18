import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pelanggan.dart';
import '../providers/customer_provider.dart';
import '../services/api_service.dart';
import '../widgets/api_error_widget.dart';
import '../widgets/customer_card.dart';
import 'add_customer_screen.dart';

class CustomerManagementScreen extends StatefulWidget {
  const CustomerManagementScreen({super.key});

  @override
  State<CustomerManagementScreen> createState() =>
      _CustomerManagementScreenState();
}

class _CustomerManagementScreenState extends State<CustomerManagementScreen> {
  String _keyword = '';
  String? _prosesId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CustomerProvider>().loadPelanggan();
    });
  }

  String _pesanError(Object error) {
    if (error is ApiException) {
      return error.message;
    }

    return 'Terjadi kesalahan saat memproses data pelanggan';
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
    final hasil = await Navigator.push<Pelanggan>(
      context,
      MaterialPageRoute(builder: (context) => const AddCustomerScreen()),
    );

    if (!mounted || hasil == null) return;
    _tampilkanPesan('Pelanggan berhasil ditambahkan');
  }

  Future<void> _bukaEdit(Pelanggan pelanggan) async {
    if (pelanggan.id == 'UMUM') {
      _tampilkanPesan('Pelanggan Umum tidak dapat diubah.');
      return;
    }

    final hasil = await Navigator.push<Pelanggan>(
      context,
      MaterialPageRoute(
        builder: (context) => AddCustomerScreen(pelangganAwal: pelanggan),
      ),
    );

    if (!mounted || hasil == null) return;
    _tampilkanPesan('Pelanggan berhasil diperbarui');
  }

  Future<void> _hapus(Pelanggan pelanggan) async {
    if (pelanggan.id == 'UMUM') return;

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Pelanggan'),
          content: Text(
            'Hapus pelanggan ${pelanggan.nama}? '
            'Tindakan ini tidak dapat dibatalkan.',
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
      _prosesId = pelanggan.id;
    });

    try {
      await context.read<CustomerProvider>().hapusPelanggan(pelanggan.id);
      _tampilkanPesan('Pelanggan berhasil dihapus');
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
    final provider = context.watch<CustomerProvider>();
    final daftar = provider.cariPelanggan(_keyword);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Pelanggan'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: provider.isLoading ? null : provider.loadPelanggan,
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
                  hintText: 'Cari nama, nomor WhatsApp, atau alamat',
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
        label: const Text('Tambah Pelanggan'),
      ),
    );
  }

  Widget _buildContent(CustomerProvider provider, List<Pelanggan> daftar) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null) {
      return ApiErrorWidget(
        message: provider.errorMessage!,
        onRetry: provider.loadPelanggan,
      );
    }

    if (daftar.isEmpty) {
      return RefreshIndicator(
        onRefresh: provider.loadPelanggan,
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
                      Icons.person_search_outlined,
                      size: 56,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      provider.pelanggan.isEmpty
                          ? 'Belum ada data pelanggan'
                          : 'Pelanggan tidak ditemukan',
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
      onRefresh: provider.loadPelanggan,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        itemCount: daftar.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final pelanggan = daftar[index];
          final sedangDiproses = _prosesId == pelanggan.id;

          return CustomerCard(
            pelanggan: pelanggan,
            onTap: () => _bukaEdit(pelanggan),
            trailing: sedangDiproses
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : PopupMenuButton<String>(
                    tooltip: 'Aksi pelanggan',
                    icon: const Icon(Icons.more_vert),
                    onSelected: (aksi) {
                      if (aksi == 'edit') {
                        _bukaEdit(pelanggan);
                      } else if (aksi == 'hapus') {
                        _hapus(pelanggan);
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem<String>(
                        value: 'edit',
                        enabled: pelanggan.id != 'UMUM',
                        child: const Row(
                          children: [
                            Icon(Icons.edit_outlined),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'hapus',
                        enabled: pelanggan.id != 'UMUM',
                        child: const Row(
                          children: [
                            Icon(Icons.delete_outline),
                            SizedBox(width: 8),
                            Text('Hapus'),
                          ],
                        ),
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }
}
