// import 'package:cloud_firestore/cloud_firestore.dart';

// class FirestoreService {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   // ============ CRUD BUKU ============

//   /// Tambah buku baru ke Firestore
//   Future<void> tambahBuku({
//     required String idBuku,
//     required String judul,
//     required String pengarang,
//     required String penerbit,
//     required String kategori,
//     required int stok, required String image,
//   }) async {
//     try {
//       await _firestore.collection('buku').doc(idBuku).set({
//         'idBuku': idBuku,
//         'judul': judul,
//         'pengarang': pengarang,
//         'penerbit': penerbit,
//         'kategori': kategori,
//         'stok': stok,
//         'createdAt': FieldValue.serverTimestamp(),
//       });
//       print('✅ Buku "$judul" berhasil ditambahkan ke Firestore');
//     } catch (e) {
//       print('❌ Error tambah buku: $e');
//       rethrow;
//     }
//   }

//   /// Ambil semua buku
//   Future<List<Map<String, dynamic>>> semuaBuku() async {
//     try {
//       final snapshot = await _firestore.collection('buku').get();
//       return snapshot.docs.map((doc) => doc.data()).toList();
//     } catch (e) {
//       print('❌ Error ambil buku: $e');
//       rethrow;
//     }
//   }

//   /// Stream untuk semua buku (real-time)
//   Stream<List<Map<String, dynamic>>> bukuStream() {
//     return _firestore
//         .collection('buku')
//         .orderBy('createdAt', descending: true)
//         .snapshots()
//         .map((snapshot) {
//       return snapshot.docs.map((doc) => doc.data()).toList();
//     });
//   }

//   /// Ambil buku berdasarkan kategori
//   Future<List<Map<String, dynamic>>> bukuByKategori(String kategori) async {
//     try {
//       final snapshot = await _firestore
//           .collection('buku')
//           .where('kategori', isEqualTo: kategori)
//           .get();
//       return snapshot.docs.map((doc) => doc.data()).toList();
//     } catch (e) {
//       print('❌ Error ambil buku by kategori: $e');
//       rethrow;
//     }
//   }

//   /// Update stok buku
//   Future<void> updateStokBuku(String idBuku, int stokBaru) async {
//     try {
//       await _firestore.collection('buku').doc(idBuku).update({
//         'stok': stokBaru,
//       });
//     } catch (e) {
//       print('❌ Error update stok: $e');
//       rethrow;
//     }
//   }

//   /// Hapus buku
//   Future<void> hapusBuku(String idBuku) async {
//     try {
//       await _firestore.collection('buku').doc(idBuku).delete();
//     } catch (e) {
//       print('❌ Error hapus buku: $e');
//       rethrow;
//     }
//   }

//   // ============ CRUD PINJAMAN ============

//   /// Tambah pinjaman baru
//   Future<void> tambahPinjaman({
//     required String idPinjaman,
//     required String idSiswa,
//     required String namaSiswa,
//     required String idBuku,
//     required String judulBuku,
//     required String pengarang,
//     required DateTime tanggalPinjam,
//     required DateTime tanggalKembali,
//   }) async {
//     try {
//       await _firestore.collection('pinjaman').doc(idPinjaman).set({
//         'idPinjaman': idPinjaman,
//         'idSiswa': idSiswa,
//         'namaSiswa': namaSiswa,
//         'idBuku': idBuku,
//         'judulBuku': judulBuku,
//         'pengarang': pengarang,
//         'tanggalPinjam': Timestamp.fromDate(tanggalPinjam),
//         'tanggalKembali': Timestamp.fromDate(tanggalKembali),
//         'status': 'dipinjam',
//         'createdAt': FieldValue.serverTimestamp(),
//       });
//       print('✅ Pinjaman berhasil ditambahkan ke Firestore');
//     } catch (e) {
//       print('❌ Error tambah pinjaman: $e');
//       rethrow;
//     }
//   }

//   /// Ambil semua pinjaman
//   Future<List<Map<String, dynamic>>> semuaPinjaman() async {
//     try {
//       final snapshot = await _firestore.collection('pinjaman').get();
//       return snapshot.docs.map((doc) => doc.data()).toList();
//     } catch (e) {
//       print('❌ Error ambil pinjaman: $e');
//       rethrow;
//     }
//   }

//   /// Ambil pinjaman berdasarkan ID siswa
//   Future<List<Map<String, dynamic>>> pinjamanSiswa(String idSiswa) async {
//     try {
//       final snapshot = await _firestore
//           .collection('pinjaman')
//           .where('idSiswa', isEqualTo: idSiswa)
//           .get();
//       return snapshot.docs.map((doc) => doc.data()).toList();
//     } catch (e) {
//       print('❌ Error ambil pinjaman siswa: $e');
//       rethrow;
//     }
//   }

//   /// Stream pinjaman siswa (real-time)
//   Stream<List<Map<String, dynamic>>> pinjamanSiswaStream(String idSiswa) {
//     return _firestore
//         .collection('pinjaman')
//         .where('idSiswa', isEqualTo: idSiswa)
//         .orderBy('createdAt', descending: true)
//         .snapshots()
//         .map((snapshot) {
//       return snapshot.docs.map((doc) => doc.data()).toList();
//     });
//   }

//   /// Update status pinjaman (dikembalikan)
//   Future<void> kembalikanBuku(String idPinjaman) async {
//     try {
//       await _firestore.collection('pinjaman').doc(idPinjaman).update({
//         'status': 'dikembalikan',
//         'tanggalDikembalikan': FieldValue.serverTimestamp(),
//       });
//     } catch (e) {
//       print('❌ Error kembalikan buku: $e');
//       rethrow;
//     }
//   }

//   /// Hapus pinjaman
//   Future<void> hapusPinjaman(String idPinjaman) async {
//     try {
//       await _firestore.collection('pinjaman').doc(idPinjaman).delete();
//     } catch (e) {
//       print('❌ Error hapus pinjaman: $e');
//       rethrow;
//     }
//   }

//   /// Approve pinjaman (ubah status)
//   Future<void> approvePinjaman(String idPinjaman) async {
//     try {
//       await _firestore.collection('pinjaman').doc(idPinjaman).update({
//         'statusAdmin': 'Disetujui',
//         'approvedAt': FieldValue.serverTimestamp(),
//       });
//       print('✅ Pinjaman disetujui');
//     } catch (e) {
//       print('❌ Error approve pinjaman: $e');
//       rethrow;
//     }
//   }

//   /// Reject pinjaman (ubah status)
//   Future<void> rejectPinjaman(String idPinjaman) async {
//     try {
//       await _firestore.collection('pinjaman').doc(idPinjaman).update({
//         'statusAdmin': 'Ditolak',
//         'rejectedAt': FieldValue.serverTimestamp(),
//       });
//       print('✅ Pinjaman ditolak');
//     } catch (e) {
//       print('❌ Error reject pinjaman: $e');
//       rethrow;
//     }
//   }

//   /// Stream semua pinjaman pending (untuk admin approval)
//   Stream<List<Map<String, dynamic>>> pinjamanPendingStream() {
//     return _firestore
//         .collection('pinjaman')
//         .orderBy('createdAt', descending: true)
//         .snapshots()
//         .map((snapshot) {
//       return snapshot.docs.map((doc) => doc.data()).toList();
//     });
//   }

//   /// Confirm return pinjaman (ubah status pengembalian)
//   Future<void> confirmReturnBuku(String idPinjaman) async {
//     try {
//       await _firestore.collection('pinjaman').doc(idPinjaman).update({
//         'statusPengembalian': 'Dikembalikan',
//         'tanggalDikembalikan': FieldValue.serverTimestamp(),
//       });
//       print('✅ Pengembalian buku dikonfirmasi');
//     } catch (e) {
//       print('❌ Error confirm return: $e');
//       rethrow;
//     }
//   }

//   // ============ CRUD SISWA ============

//   /// Tambah siswa baru
//   Future<void> tambahSiswa({
//     required String idSiswa,
//     required String nama,
//     required String email,
//     String? kelas,
//     String? nisn,
//     String? password,
//     String role = 'siswa',
//   }) async {
//     try {
//       final data = {
//         'idSiswa': idSiswa,
//         'nama': nama,
//         'email': email,
//         if (kelas != null) 'kelas': kelas,
//         if (nisn != null) 'nisn': nisn,
//         if (password != null) 'password': password,
//         'role': role,
//         'createdAt': FieldValue.serverTimestamp(),
//       };
//       await _firestore.collection('siswa').doc(idSiswa).set(data);
//       print('✅ Siswa "$nama" berhasil ditambahkan ke Firestore');
//     } catch (e) {
//       print('❌ Error tambah siswa: $e');
//       rethrow;
//     }
//   }

//   /// Ambil semua siswa
//   Future<List<Map<String, dynamic>>> semuaSiswa() async {
//     try {
//       final snapshot = await _firestore.collection('siswa').get();
//       return snapshot.docs.map((doc) => doc.data()).toList();
//     } catch (e) {
//       print('❌ Error ambil siswa: $e');
//       rethrow;
//     }
//   }

//   /// Stream semua siswa (real-time)
//   Stream<List<Map<String, dynamic>>> siswaStream() {
//     return _firestore
//         .collection('siswa')
//         .orderBy('createdAt', descending: true)
//         .snapshots()
//         .map((snapshot) {
//       return snapshot.docs.map((doc) => doc.data()).toList();
//     });
//   }

//   /// Hapus siswa
//   Future<void> hapusSiswa(String idSiswa) async {
//     try {
//       await _firestore.collection('siswa').doc(idSiswa).delete();
//     } catch (e) {
//       print('❌ Error hapus siswa: $e');
//       rethrow;
//     }
//   }
// }
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ============ CRUD BUKU ============

  Future<void> tambahBuku({
    required String idBuku,
    required String judul,
    required String pengarang,
    required String penerbit,
    required String kategori,
    required int stok, 
    required String image,
  }) async {
    try {
      await _firestore.collection('buku').doc(idBuku).set({
        'idBuku': idBuku,
        'judul': judul,
        'pengarang': pengarang,
        'penerbit': penerbit,
        'kategori': kategori,
        'stok': stok,
        'image': image,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<Map<String, dynamic>>> bukuStream() {
    return _firestore
        .collection('buku')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  // ============ CRUD PINJAMAN (BAGIAN INI YANG DIPERBAIKI) ============

  /// Tambah pinjaman baru (Memastikan masuk ke koleksi 'peminjaman')
  Future<void> tambahPinjaman({
    required String idPinjaman,
    required String idSiswa,
    required String namaSiswa,
    required String nisn, // Tambahkan NISN agar filter di admin jalan
    required String idBuku,
    required String judulBuku,
    required String pengarang,
    required String image,
    required DateTime tanggalPinjam,
    required DateTime tanggalKembali,
  }) async {
    try {
      // MENGGUNAKAN KOLEKSI 'peminjaman' (Sesuai dengan yang dibaca KonfirmasiPinjamanPage)
      await _firestore.collection('peminjaman').doc(idPinjaman).set({
        'idPinjaman': idPinjaman,
        'idSiswa': idSiswa,
        'namaSiswa': namaSiswa,
        'nisn': nisn,
        'idBuku': idBuku,
        'judul': judulBuku, // Key disamakan dengan UI: 'judul'
        'pengarang': pengarang,
        'image': image,
        'tanggalPinjam': Timestamp.fromDate(tanggalPinjam),
        'tanggalKembali': Timestamp.fromDate(tanggalKembali),
        'statusAdmin': 'Pending', // Status ini yang difilter oleh Admin
        'statusPengembalian': 'Belum Kembali',
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('✅ Permintaan pinjaman berhasil dikirim');
    } catch (e) {
      print('❌ Error tambah pinjaman: $e');
      rethrow;
    }
  }

  /// Stream untuk pinjaman pending (Dipakai di KonfirmasiPinjamanPage)
  Stream<List<Map<String, dynamic>>> pinjamanPendingStream() {
    return _firestore
        .collection('peminjaman') // Pastikan nama koleksi sama
        .where('statusAdmin', isEqualTo: 'Pending')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data();
        data['docId'] = doc.id; // Digunakan admin untuk update status
        return data;
      }).toList();
    });
  }

  /// Fungsi Approve Pinjaman
  Future<void> approvePinjaman(String docId) async {
    try {
      await _firestore.collection('peminjaman').doc(docId).update({
        'statusAdmin': 'Disetujui',
        'approvedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  /// Fungsi Reject Pinjaman
  Future<void> rejectPinjaman(String docId) async {
    try {
      await _firestore.collection('peminjaman').doc(docId).update({
        'statusAdmin': 'Ditolak',
        'rejectedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  // ============ PENYEMPURNAAN LAINNYA ============

  /// Konfirmasi pengembalian buku (Stok bertambah otomatis)
  Future<void> konfirmasiPengembalian({
    required String docIdPeminjaman,
    required String idBuku,
    required String judulBuku,
    required String namaSiswa,
    required String nisn,
  }) async {
    try {
      WriteBatch batch = _firestore.batch();

      DocumentReference peminjamanRef = _firestore.collection('peminjaman').doc(docIdPeminjaman);
      batch.update(peminjamanRef, {
        'statusPengembalian': 'Selesai',
        'tanggalDikembalikanAsli': FieldValue.serverTimestamp(),
      });

      if (idBuku.isNotEmpty) {
        DocumentReference bukuRef = _firestore.collection('buku').doc(idBuku);
        batch.update(bukuRef, {'stok': FieldValue.increment(1)});
      }

      await batch.commit();
    } catch (e) {
      rethrow;
    }
  }

  /// Stream untuk pengembalian pending (Dipakai di KonfirmasiPengembalianPage)
  Stream<List<Map<String, dynamic>>> pengembalianPendingStream() {
    return _firestore
        .collection('peminjaman')
        .where('statusPengembalian', isEqualTo: 'Belum Kembali')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data();
        data['docId'] = doc.id;
        return data;
      }).toList();
    });
  }

  Future<void> tambahSiswa({required String idSiswa, required String nama, required String email, required String kelas, required String nisn, required String password, required String role}) async {}
  
  // Tambahkan fungsi-fungsi lain yang Anda perlukan di bawah ini...
}