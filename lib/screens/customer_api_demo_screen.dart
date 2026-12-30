import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pelanggan.dart';
import '../services/customer_service.dart';

class CustomerApiDemoScreen extends StatefulWidget {
  final CustomerService? service;

  const CustomerApiDemoScreen({super.key, this.service});

  @override
  State<CustomerApiDemoScreen> createState() => _CustomerApiDemoScreenState();
}

class _CustomerApiDemoScreenState extends State<CustomerApiDemoScreen> {
  late final CustomerService _service;
  late Future<List<Pelanggan>> futurePelanggan;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? context.read<CustomerService>();
    futurePelanggan = _service.getPelanggan();
  }

  void refreshData() {
    setState(() {
      futurePelanggan = _service.getPelanggan();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Pelanggan'),
        actions: [
          IconButton(onPressed: refreshData, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: FutureBuilder<List<Pelanggan>>(
        future: futurePelanggan,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.wifi_off, size: 60),
                  const Text('Gagal mengambil data'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: refreshData,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final pelanggan = snapshot.data ?? [];

          if (pelanggan.isEmpty) {
            return const Center(child: Text('Belum ada data pelanggan'));
          }

          return ListView.builder(
            itemCount: pelanggan.length,
            itemBuilder: (context, index) {
              final item = pelanggan[index];
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(item.nama),
                subtitle: Text(item.kontak),
              );
            },
          );
        },
      ),
    );
  }
}
