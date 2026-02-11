import 'package:firebase_database/firebase_database.dart';

class FirebaseDatabaseService {
  final FirebaseDatabase _database = FirebaseDatabase.instance;

  // Reference untuk data pinjaman buku
  DatabaseReference get pinjamanRef => _database.ref().child('pinjaman');

  // Reference untuk data siswa
  DatabaseReference get siswaRef => _database.ref().child('siswa');

  // Reference untuk data buku
  DatabaseReference get bukuRef => _database.ref().child('buku');

  // ============ CRUD PINJAMAN BUKU ============

  /// Tambah pinjaman baru
  Future<void> tambahPinjaman({
    required String idPinjaman,
    required String idSiswa,
    required String namaSiswa,
    required String idBuku,
    required String judulBuku,
    required String pengarang,
    required DateTime tanggalPinjam,
    required DateTime tanggalKembali, required image,
  }) async {
    try {
      await pinjamanRef.child(idPinjaman).set({
        'idPinjaman': idPinjaman,
        'idSiswa': idSiswa,
        'namaSiswa': namaSiswa,
        'idBuku': idBuku,
        'judulBuku': judulBuku,
        'pengarang': pengarang,
        'tanggalPinjam': tanggalPinjam.toIso8601String(),
        'tanggalKembali': tanggalKembali.toIso8601String(),
        'status': 'dipinjam',
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error tambah pinjaman: $e');
      rethrow;
    }
  }

  /// Ambil semua pinjaman
  Future<List<Map<String, dynamic>>> semuaPinjaman() async {
    try {
      final snapshot = await pinjamanRef.get();
      List<Map<String, dynamic>> list = [];

      if (snapshot.exists) {
        final data = snapshot.value as Map;
        data.forEach((key, value) {
          list.add(Map<String, dynamic>.from(value));
        });
      }
      return list;
    } catch (e) {
      print('Error ambil pinjaman: $e');
      rethrow;
    }
  }

  /// Ambil pinjaman berdasarkan ID siswa
  Future<List<Map<String, dynamic>>> pinjamanSiswa(String idSiswa) async {
    try {
      final snapshot = await pinjamanRef.get();
      List<Map<String, dynamic>> list = [];

      if (snapshot.exists) {
        final data = snapshot.value as Map;
        data.forEach((key, value) {
          if (value['idSiswa'] == idSiswa) {
            list.add(Map<String, dynamic>.from(value));
          }
        });
      }
      return list;
    } catch (e) {
      print('Error ambil pinjaman siswa: $e');
      rethrow;
    }
  }

  /// Update status pinjaman (dikembalikan)
  Future<void> kembalikanBuku(String idPinjaman) async {
    try {
      await pinjamanRef.child(idPinjaman).update({
        'status': 'dikembalikan',
        'tanggalDikembalikan': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error kembalikan buku: $e');
      rethrow;
    }
  }

  /// Hapus pinjaman
  Future<void> hapusPinjaman(String idPinjaman) async {
    try {
      await pinjamanRef.child(idPinjaman).remove();
    } catch (e) {
      print('Error hapus pinjaman: $e');
      rethrow;
    }
  }

  // ============ REALTIME LISTENING ============

  /// Stream untuk mendengarkan perubahan pinjaman real-time
  Stream<List<Map<String, dynamic>>> pinjamanStream() {
    return pinjamanRef.onValue.map((event) {
      List<Map<String, dynamic>> list = [];
      if (event.snapshot.exists) {
        final data = event.snapshot.value as Map;
        data.forEach((key, value) {
          list.add(Map<String, dynamic>.from(value));
        });
      }
      return list;
    });
  }

  /// Stream untuk pinjaman siswa tertentu (real-time)
  Stream<List<Map<String, dynamic>>> pinjamanSiswaStream(String nisn) {
    return pinjamanRef.onValue.map((event) {
      List<Map<String, dynamic>> list = [];
      if (event.snapshot.exists) {
        final data = event.snapshot.value as Map;
        data.forEach((key, value) {
          if (value['nisn'] == nisn) {
            list.add(Map<String, dynamic>.from(value));
          }
        });
      }
      return list;
    });
  }

  // ============ CRUD DATA BUKU ============

  /// Tambah buku baru
  Future<void> tambahBuku({
    required String idBuku,
    required String judul,
    required String pengarang,
    required String penerbit,
    required String kategori,
    required int stok,
  }) async {
    try {
      await bukuRef.child(idBuku).set({
        'idBuku': idBuku,
        'judul': judul,
        'pengarang': pengarang,
        'penerbit': penerbit,
        'kategori': kategori,
        'stok': stok,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error tambah buku: $e');
      rethrow;
    }
  }

  /// Ambil semua buku
  Future<List<Map<String, dynamic>>> semuaBuku() async {
    try {
      final snapshot = await bukuRef.get();
      List<Map<String, dynamic>> list = [];

      if (snapshot.exists) {
        final data = snapshot.value as Map;
        data.forEach((key, value) {
          list.add(Map<String, dynamic>.from(value));
        });
      }
      return list;
    } catch (e) {
      print('Error ambil buku: $e');
      rethrow;
    }
  }

  /// Stream untuk semua buku (real-time)
  Stream<List<Map<String, dynamic>>> bukuStream() {
    return bukuRef.onValue.map((event) {
      List<Map<String, dynamic>> list = [];
      if (event.snapshot.exists) {
        final data = event.snapshot.value as Map;
        data.forEach((key, value) {
          list.add(Map<String, dynamic>.from(value));
        });
      }
      return list;
    });
  }

  /// Update stok buku
  Future<void> updateStokBuku(String idBuku, int stokBaru) async {
    try {
      await bukuRef.child(idBuku).update({
        'stok': stokBaru,
      });
    } catch (e) {
      print('Error update stok buku: $e');
      rethrow;
    }
  }

  /// Hapus buku
  Future<void> hapusBuku(String idBuku) async {
    try {
      await bukuRef.child(idBuku).remove();
    } catch (e) {
      print('Error hapus buku: $e');
      rethrow;
    }
  }

  // ============ CRUD DATA SISWA ============

  /// Tambah siswa baru
  Future<void> tambahSiswa({
    required String idSiswa,
    required String nama,
    required String email,
    required String kelas,
  }) async {
    try {
      await siswaRef.child(idSiswa).set({
        'idSiswa': idSiswa,
        'nama': nama,
        'email': email,
        'kelas': kelas,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error tambah siswa: $e');
      rethrow;
    }
  }

  /// Ambil semua siswa
  Future<List<Map<String, dynamic>>> semuaSiswa() async {
    try {
      final snapshot = await siswaRef.get();
      List<Map<String, dynamic>> list = [];

      if (snapshot.exists) {
        final data = snapshot.value as Map;
        data.forEach((key, value) {
          list.add(Map<String, dynamic>.from(value));
        });
      }
      return list;
    } catch (e) {
      print('Error ambil siswa: $e');
      rethrow;
    }
  }

  /// Stream untuk semua siswa (real-time)
  Stream<List<Map<String, dynamic>>> siswaStream() {
    return siswaRef.onValue.map((event) {
      List<Map<String, dynamic>> list = [];
      if (event.snapshot.exists) {
        final data = event.snapshot.value as Map;
        data.forEach((key, value) {
          list.add(Map<String, dynamic>.from(value));
        });
      }
      return list;
    });
  }

  /// Hapus siswa
  Future<void> hapusSiswa(String idSiswa) async {
    try {
      await siswaRef.child(idSiswa).remove();
    } catch (e) {
      print('Error hapus siswa: $e');
      rethrow;
    }
  }
}
