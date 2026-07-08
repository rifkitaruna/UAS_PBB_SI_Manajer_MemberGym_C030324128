class Member {
  Member({
    required this.id,
    required this.username,
    required this.name,
    required this.address,
    required this.email,
    required this.phone,
    required this.password,
    required this.role,
    required this.tanggalDaftar,
    // Field Tambahan Khusus Gym
    required this.statusMembership,
    this.tanggalKadaluarsa,
    this.jenisPaket,
  });

  final String id;
  final String username;
  final String name;
  final String address;
  final String email;
  final String phone;
  final String password;
  final String role;
  final DateTime tanggalDaftar;
  // Properti Baru
  final String statusMembership;
  final DateTime? tanggalKadaluarsa;
  final String? jenisPaket;

  factory Member.fromJson(Map<String, dynamic> json) {
    final payload = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : json;

    return Member(
      id: payload['id']?.toString() ?? payload['id_anggota']?.toString() ?? '',
      username: payload['username']?.toString() ?? '',
      name: payload['name']?.toString() ?? payload['nama']?.toString() ?? '',
      address: payload['address']?.toString() ?? payload['alamat']?.toString() ?? '',
      email: payload['email']?.toString() ?? '',
      phone: payload['phone']?.toString() ?? payload['no_hp']?.toString() ?? '',
      password: payload['password']?.toString() ?? '',
      role: payload['role']?.toString() ?? 'pelanggan',
      tanggalDaftar: DateTime.tryParse(
            payload['tanggalDaftar']?.toString() ?? payload['tanggal_daftar']?.toString() ?? '',
          ) ??
          DateTime.now(),
      // Parsing Data Baru dari JSON Backend Laravel
      statusMembership: payload['status_membership']?.toString() ?? 'Nonaktif',
      tanggalKadaluarsa: payload['tanggal_kadaluarsa'] != null
          ? DateTime.tryParse(payload['tanggal_kadaluarsa'].toString())
          : null,
      jenisPaket: payload['jenis_paket']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'name': name,
      'alamat': address,
      'email': email,
      'no_hp': phone,
      'password': password,
      'role': role,
      'tanggalDaftar': tanggalDaftar.toIso8601String(),
      // Data Baru Dikirim ke Backend dalam Format Snake Case (Khas Laravel)
      'status_membership': statusMembership,
      'tanggal_kadaluarsa': tanggalKadaluarsa?.toIso8601String().substring(0, 10), // Hanya YYYY-MM-DD
      'jenis_paket': jenisPaket,
    };
  }

  Member copyWith({
    String? id,
    String? username,
    String? name,
    String? address,
    String? email,
    String? phone,
    String? password,
    String? role,
    DateTime? tanggalDaftar,
    // CopyWith untuk Properti Baru
    String? statusMembership,
    DateTime? tanggalKadaluarsa,
    String? jenisPaket,
  }) {
    return Member(
      id: id ?? this.id,
      username: username ?? this.username,
      name: name ?? this.name,
      address: address ?? this.address,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      role: role ?? this.role,
      tanggalDaftar: tanggalDaftar ?? this.tanggalDaftar,
      statusMembership: statusMembership ?? this.statusMembership,
      tanggalKadaluarsa: tanggalKadaluarsa ?? this.tanggalKadaluarsa,
      jenisPaket: jenisPaket ?? this.jenisPaket,
    );
  }
}