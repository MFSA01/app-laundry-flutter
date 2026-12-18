import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pelanggan.dart';
import '../models/item_laundry.dart';
import '../providers/service_provider.dart';
import '../providers/transaction_provider.dart';
import '../widgets/customer_card.dart';
import '../widgets/laundry_item_card.dart';
import '../utils/currency_formatter.dart';
import 'customer_screen.dart';
import 'add_service_screen.dart';
import 'payment_screen.dart';

class TransactionScreen extends StatefulWidget {
  final Pelanggan pelanggan;

  const TransactionScreen({super.key, required this.pelanggan});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  Future<void> tambahLayanan() async {
    final serviceProvider = context.read<ServiceProvider>();
    await serviceProvider.loadLayanan();

    if (!mounted) return;

    if (serviceProvider.errorMessage != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(serviceProvider.errorMessage!)));
      return;
    }

    if (serviceProvider.layanan.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada layanan laundry')),
      );
      return;
    }

    final item = await Navigator.push<ItemLaundry>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddServiceScreen(daftarLayanan: serviceProvider.layanan),
      ),
    );

    if (!mounted || item == null) return;

    context.read<TransactionProvider>().tambahItem(item);
  }

  Future<void> editItem(ItemLaundry item) async {
    final provider = context.read<ServiceProvider>();
    await provider.loadLayanan();

    if (!mounted) return;

    if (provider.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Gagal mengambil layanan')));
      return;
    }

    if (provider.layanan.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada layanan laundry')),
      );
      return;
    }

    final hasil = await Navigator.push<ItemLaundry>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddServiceScreen(daftarLayanan: provider.layanan, itemAwal: item),
      ),
    );

    if (!mounted || hasil == null) return;

    context.read<TransactionProvider>().ubahItem(hasil);
  }

  Future<void> hapusItem(ItemLaundry item) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Item'),
          content: Text('Hapus layanan ${item.layanan.nama}?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (!mounted || konfirmasi != true) return;

    context.read<TransactionProvider>().hapusItem(item.id);
  }

  Future<void> ubahPelanggan() async {
    final hasil = await Navigator.push<Pelanggan>(
      context,
      MaterialPageRoute(builder: (context) => const CustomerScreen()),
    );

    if (!mounted || hasil == null) return;

    context.read<TransactionProvider>().pilihPelanggan(hasil);
  }

  Future<void> pilihEstimasi() async {
    final sekarang = DateTime.now();

    final tanggal = await showDatePicker(
      context: context,
      initialDate: sekarang.add(const Duration(days: 1)),
      firstDate: sekarang,
      lastDate: sekarang.add(const Duration(days: 365)),
    );

    if (!mounted || tanggal == null) return;

    final waktu = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 17, minute: 0),
    );

    if (!mounted || waktu == null) return;

    final estimasi = DateTime(
      tanggal.year,
      tanggal.month,
      tanggal.day,
      waktu.hour,
      waktu.minute,
    );

    if (estimasi.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Estimasi tidak boleh di masa lalu')),
      );

      return;
    }

    context.read<TransactionProvider>().ubahEstimasi(estimasi);
  }

  String formatEstimasi(DateTime? tanggal) {
    if (tanggal == null) {
      return 'Pilih estimasi';
    }

    final jam = tanggal.hour.toString().padLeft(2, '0');
    final menit = tanggal.minute.toString().padLeft(2, '0');

    return '${tanggal.day}/${tanggal.month}/'
        '${tanggal.year}, $jam:$menit';
  }

  @override
  Widget build(BuildContext context) {
    final transaksi = context.watch<TransactionProvider>();
    final serviceProvider = context.watch<ServiceProvider>();

    final pelanggan = transaksi.pelanggan ?? widget.pelanggan;

    return Scaffold(
      appBar: AppBar(title: const Text('Transaksi Baru')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomerCard(pelanggan: pelanggan, onTap: ubahPelanggan),
              const SizedBox(height: 24),
              const Text(
                'Item Laundry',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (transaksi.isEmpty)
                const Card(
                  child: SizedBox(
                    height: 120,
                    width: double.infinity,
                    child: Center(child: Text('Belum ada layanan')),
                  ),
                ),
              ...transaksi.items.map((item) {
                return LaundryItemCard(
                  item: item,
                  onEdit: () => editItem(item),
                  onDelete: () => hapusItem(item),
                );
              }),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: serviceProvider.isLoading ? null : tambahLayanan,
                  icon: serviceProvider.isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add),
                  label: Text(
                    serviceProvider.isLoading
                        ? 'Mengambil layanan...'
                        : 'Tambah Layanan',
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                initialValue: transaksi.catatan,
                maxLines: 3,
                onChanged: (value) {
                  context.read<TransactionProvider>().ubahCatatan(value);
                },
                decoration: const InputDecoration(
                  labelText: 'Catatan Transaksi',
                  prefixIcon: Icon(Icons.notes),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.calendar_month),
                  title: const Text('Estimasi Selesai'),
                  subtitle: Text(formatEstimasi(transaksi.estimasiSelesai)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: pilihEstimasi,
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Subtotal',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        formatRupiah(transaksi.subtotal),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: transaksi.isEmpty
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PaymentScreen(),
                      ),
                    );
                  },
            child: const Text('Lanjut Pembayaran'),
          ),
        ),
      ),
    );
  }
}
