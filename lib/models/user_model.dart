import 'package:cloud_firestore/cloud_firestore.dart';

class SiswaModel {
  final String id; // sesuai DBML: id (primary key)
  final String username; // sesuai DBML: username (dari nama)
  final String role; // sesuai DBML: role
  final DateTime? createdAt; // sesuai DBML: created_at

  // Field tambahan untuk project ini
  final String nama;
  final String email;
  final String? kelas;
  final String? nisn;
  final String? password;

  SiswaModel({
    required this.id,
    required this.username,
    required this.role,
    this.createdAt,
    // tambahan
    this.nama = '',
    this.email = '',
    this.kelas,
    this.nisn,
    this.password,
  });

  // Factory constructor sesuai DBML schema
  factory SiswaModel.fromMap(Map<String, dynamic> map, String docId) {
    Timestamp? ts = map['created_at'] as Timestamp?;
    return SiswaModel(
      id: (map['id'] as String?) ?? docId,
      username: map['username'] ?? map['nama'] ?? '', // backward compatibility
      role: map['role'] ?? 'siswa',
      createdAt: ts?.toDate(),
      // tambahan
      nama: map['nama'] ?? map['username'] ?? '',
      email: map['email'] ?? '',
      kelas: map['kelas'] as String?,
      nisn: map['nisn'] as String?,
      password: map['password'] as String?,
    );
  }

  // Convert ke Map sesuai DBML schema + tambahan
  Map<String, dynamic> toMap({bool serverTimestamp = false}) {
    final map = <String, dynamic>{
      'id': id,
      'username': username, // sesuai DBML
      'role': role, // sesuai DBML
      // tambahan untuk project
      'nama': nama,
      'email': email,
      if (kelas != null) 'kelas': kelas,
      if (nisn != null) 'nisn': nisn,
      if (password != null) 'password': password,
    };
    if (serverTimestamp) {
      map['created_at'] = FieldValue.serverTimestamp(); // sesuai DBML
    } else if (createdAt != null) {
      map['created_at'] = Timestamp.fromDate(createdAt!);
    }
    return map;
  }

  // Copy with untuk update
  SiswaModel copyWith({
    String? id,
    String? username,
    String? role,
    DateTime? createdAt,
    String? nama,
    String? email,
    String? kelas,
    String? nisn,
    String? password,
  }) {
    return SiswaModel(
      id: id ?? this.id,
      username: username ?? this.username,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      kelas: kelas ?? this.kelas,
      nisn: nisn ?? this.nisn,
      password: password ?? this.password,
    );
  }

  // Override toString untuk debugging
  @override
  String toString() {
    return 'SiswaModel(id: $id, username: $username, role: $role, nama: $nama, email: $email)';
  }

  // Override equality
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SiswaModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
