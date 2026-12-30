import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Data profil pengguna yang dapat diubah melalui form edit profil.
class ProfileData {
  final String nama;
  final String email;
  final String telepon;
  final String namaLaundry;

  const ProfileData({
    required this.nama,
    required this.email,
    required this.telepon,
    required this.namaLaundry,
  });
}

class EditProfileScreen extends StatefulWidget {
  final ProfileData profil;

  final bool emailReadOnly;
  const EditProfileScreen({
    super.key,
    required this.profil,
    this.emailReadOnly = false,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _namaController;
  late final TextEditingController _emailController;
  late final TextEditingController _teleponController;
  late final TextEditingController _namaLaundryController;

  @override
  void initState() {
    super.initState();

    _namaController = TextEditingController(text: widget.profil.nama);
    _emailController = TextEditingController(text: widget.profil.email);
    _teleponController = TextEditingController(text: widget.profil.telepon);
    _namaLaundryController = TextEditingController(
      text: widget.profil.namaLaundry,
    );
  }

  void simpanProfil() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final profilBaru = ProfileData(
      nama: _namaController.text.trim(),
      email: _emailController.text.trim(),
      telepon: _teleponController.text.trim(),
      namaLaundry: _namaLaundryController.text.trim(),
    );

    Navigator.pop(context, profilBaru);
  }

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _teleponController.dispose();
    _namaLaundryController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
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
                  'Nama Pengguna',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _namaController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'Masukkan nama pengguna',
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama pengguna wajib diisi';
                    }

                    if (value.trim().length < 3) {
                      return 'Nama minimal 3 karakter';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 24),
                const Text(
                  'Email',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  readOnly: widget.emailReadOnly,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'nama@email.com',
                    prefixIcon: Icon(Icons.mail_outline),
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';

                    if (email.isEmpty) {
                      return 'Email wajib diisi';
                    }

                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                        .hasMatch(email)) {
                      return 'Format email tidak valid';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 24),
                const Text(
                  'Nomor Telepon',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _teleponController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(15),
                  ],
                  decoration: const InputDecoration(
                    hintText: '081234567890',
                    prefixIcon: Icon(Icons.phone),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nomor telepon wajib diisi';
                    }

                    if (!RegExp(r'^\d{10,15}$').hasMatch(value.trim())) {
                      return 'Nomor harus terdiri dari 10–15 digit';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 24),
                const Text(
                  'Nama Laundry',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _namaLaundryController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => simpanProfil(),
                  decoration: const InputDecoration(
                    hintText: 'Nama laundry',
                    prefixIcon: Icon(Icons.storefront_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama laundry wajib diisi';
                    }

                    if (value.trim().length < 3) {
                      return 'Nama laundry minimal 3 karakter';
                    }

                    return null;
                  },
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
                          'Perubahan profil akan langsung diterapkan '
                          'pada halaman Profil.',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: simpanProfil,
                    child: const Text('Simpan'),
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
