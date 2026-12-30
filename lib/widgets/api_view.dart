import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'api_error_widget.dart';

class ApiView<T> extends StatefulWidget {
  const ApiView({super.key, required this.load, required this.builder});
  final Future<T> Function() load;
  final Widget Function(T data) builder;

  @override
  State<ApiView<T>> createState() => _ApiViewState<T>();
}

class _ApiViewState<T> extends State<ApiView<T>> {
  late Future<T> _future = widget.load();

  Future<void> _reload() async {
    setState(() => _future = widget.load());
    try {
      await _future;
    } catch (_) {
      // FutureBuilder menampilkan pesan kesalahan dan tombol coba lagi.
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          final error = snapshot.error;
          return ApiErrorWidget(
            message: error is ApiException
                ? error.message
                : 'Gagal memuat data',
            onRetry: _reload,
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return RefreshIndicator(
          onRefresh: _reload,
          child: widget.builder(snapshot.requireData),
        );
      },
    );
  }
}
