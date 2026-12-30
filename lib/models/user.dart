class User {
  const User({
    required this.id,
    required this.nama,
    required this.email,
    required this.role,
    this.telepon = '',
    this.cabang = 'SmartLaundry Pusat',
  });

  final int id;
  final String nama, email, role, telepon, cabang;

  bool get isOwner => role == 'owner';
  bool get isStaff => role == 'staff';
  String get roleLabel => isOwner ? 'Owner' : 'Staff';

  factory User.fromJson(Map<String, dynamic> json) {
    final role = json['role'];
    if (role != 'owner' && role != 'staff') {
      throw const FormatException('Peran tidak dikenal');
    }
    return User(
      id: int.parse(json['id'].toString()),
      nama: json['nama'] as String,
      email: json['email'] as String,
      role: role as String,
      telepon: json['telepon'] as String? ?? '',
      cabang: json['cabang'] as String? ?? 'SmartLaundry Pusat',
    );
  }
}
