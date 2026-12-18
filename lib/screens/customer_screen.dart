import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pelanggan.dart';
import '../providers/customer_provider.dart';
import '../widgets/api_error_widget.dart';
import '../widgets/customer_card.dart';
import 'add_customer_screen.dart';

class CustomerScreen extends StatefulWidget {
  const CustomerScreen({super.key});

  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  String keyword = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CustomerProvider>().loadPelanggan();
    });
  }

  Future<void> tambahPelanggan() async {
    final hasil = await Navigator.push<Pelanggan>(
      context,
      MaterialPageRoute(builder: (context) => const AddCustomerScreen()),
    );

    if (!mounted || hasil == null) return;

    Navigator.pop(context, hasil);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomerProvider>();
    final daftar = provider.cariPelanggan(keyword);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Pelanggan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: provider.isLoading ? null : provider.loadPelanggan,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pilih Pelanggan',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Cari nama, nomor WhatsApp, atau alamat',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) {
                  setState(() {
                    keyword = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              Expanded(child: buildContent(provider, daftar)),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: tambahPelanggan,
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah Pelanggan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildContent(CustomerProvider provider, List<Pelanggan> daftar) {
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
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.person_search_outlined, size: 56, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              'Pelanggan tidak ditemukan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadPelanggan,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: daftar.length,
        separatorBuilder: (_, _) {
          return const SizedBox(height: 8);
        },
        itemBuilder: (context, index) {
          final pelanggan = daftar[index];

          return CustomerCard(
            pelanggan: pelanggan,
            onTap: () {
              Navigator.pop(context, pelanggan);
            },
          );
        },
      ),
    );
  }
}
