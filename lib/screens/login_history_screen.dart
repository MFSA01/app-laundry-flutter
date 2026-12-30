import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/api_config.dart';
import '../services/api_service.dart';
import '../widgets/api_view.dart';

class LoginHistoryScreen extends StatelessWidget {
  const LoginHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Login')),
      body: ApiView<List<dynamic>>(
        load: () =>
            context.read<ApiService>().getList(ApiConfig.auth('history')),
        builder: (rows) => ListView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const Text('20 percobaan terakhir • WIB'),
            for (final item in rows)
              ListTile(
                leading: item['success'] == 1
                    ? const Icon(
                        Icons.check_circle_outline,
                        color: Colors.green,
                      )
                    : const Icon(Icons.error_outline, color: Colors.red),
                title: Text(item['success'] == 1 ? 'Berhasil' : 'Gagal'),
                subtitle: Text("${item['created_at']} • ${item['ip']}"),
              ),
          ],
        ),
      ),
    );
  }
}
