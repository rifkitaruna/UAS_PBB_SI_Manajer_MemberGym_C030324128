import 'package:flutter_test/flutter_test.dart';
import 'package:si_pelanggan/models/member.dart';

void main() {
  test('Member serializes to Laravel-style API payload', () {
    final member = Member(
      id: '1',
      username: 'johndoe',
      name: 'John Doe',
      address: 'Jl. Merdeka',
      email: 'john@example.com',
      phone: '081234567890',
      password: 'password123',
      role: 'pelanggan',
      tanggalDaftar: DateTime(2026, 7, 5),
    );

    final payload = member.toJson();

    expect(payload['alamat'], 'Jl. Merdeka');
    expect(payload['no_hp'], '081234567890');
  });
}
