import 'package:flutter/material.dart';

import '../models/layanan.dart';
import '../models/item_laundry.dart';
import '../utils/currency_formatter.dart';

class AddServiceScreen extends StatefulWidget {
  final List<Layanan> daftarLayanan;
  final ItemLaundry? itemAwal;

  const AddServiceScreen({
    super.key,
    required this.daftarLayanan,
    this.itemAwal,
  });

  @override
  State<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends State<AddServiceScreen> {
  late Layanan layanan;
  late String durasi;
  late double jumlah;

  final catatanController = TextEditingController();

  @override
  void initState() {
    super.initState();

    layanan = widget.itemAwal?.layanan ?? widget.daftarLayanan.first;

    durasi = widget.itemAwal?.durasi ?? 'Reguler';

    jumlah = widget.itemAwal?.jumlah ?? 1.0;

    catatanController.text = widget.itemAwal?.catatan ?? '';
  }

  int get harga => layanan.getHarga(durasi);

  int get subtotal => (jumlah * harga).round();

  double get step => layanan.satuan == 'kg' ? 0.5 : 1.0;

  void pilihLayanan(Layanan value) {
    setState(() {
      if (layanan.satuan != value.satuan) {
        jumlah = 1.0;
      }

      layanan = value;
    });
  }

  void tambahJumlah() {
    setState(() {
      jumlah += step;
    });
  }

  void kurangiJumlah() {
    if (jumlah - step >= step) {
      setState(() {
        jumlah -= step;
      });
    }
  }

  void simpanItem() {
    final catatan = catatanController.text.trim();

    final item = ItemLaundry(
      id:
          widget.itemAwal?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),

      layanan: layanan,

      durasi: durasi,

      jumlah: jumlah,

      harga: harga,

      catatan: catatan.isEmpty ? null : catatan,
    );

    Navigator.pop(context, item);
  }

  @override
  void dispose() {
    catatanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jumlahText = layanan.satuan == 'pcs'
        ? jumlah.toInt().toString()
        : jumlah.toStringAsFixed(1).replaceAll('.', ',');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.itemAwal == null ? 'Tambah Layanan' : 'Edit Layanan',
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pilih Layanan Laundry',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...widget.daftarLayanan.map((item) {
                final selected = layanan.id == item.id;

                return Card(
                  color: selected ? Colors.blue.shade50 : Colors.white,
                  child: ListTile(
                    leading: const Icon(
                      Icons.local_laundry_service,
                      color: Colors.blue,
                    ),
                    title: Text(item.nama),
                    trailing: Icon(
                      selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: selected ? Colors.blue : Colors.grey,
                    ),
                    onTap: () {
                      pilihLayanan(item);
                    },
                  ),
                );
              }),
              const SizedBox(height: 24),
              const Text(
                'Durasi',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'Reguler', label: Text('Reguler')),
                    ButtonSegment(value: 'Express', label: Text('Express')),
                  ],
                  selected: {durasi},
                  onSelectionChanged: (value) {
                    setState(() {
                      durasi = value.first;
                    });
                  },
                ),
              ),
              const SizedBox(height: 24),
              Text(
                layanan.satuan == 'kg'
                    ? 'Berat Laundry (kg)'
                    : 'Jumlah Barang (pcs)',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Card(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: jumlah > step ? kurangiJumlah : null,
                      icon: const Icon(Icons.remove),
                    ),
                    const SizedBox(width: 20),
                    Text(
                      jumlahText,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 20),
                    IconButton(
                      onPressed: tambahJumlah,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                title: Text('Harga per ${layanan.satuan}'),
                trailing: Text(
                  formatRupiah(harga),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: catatanController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Catatan Item',
                  hintText: 'Catatan tambahan',
                  prefixIcon: Icon(Icons.notes),
                ),
              ),
              const SizedBox(height: 24),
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
                        formatRupiah(subtotal),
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
          child: ElevatedButton.icon(
            onPressed: simpanItem,
            icon: Icon(widget.itemAwal == null ? Icons.add : Icons.save),
            label: Text(
              widget.itemAwal == null ? 'Tambahkan Item' : 'Simpan Perubahan',
            ),
          ),
        ),
      ),
    );
  }
}
