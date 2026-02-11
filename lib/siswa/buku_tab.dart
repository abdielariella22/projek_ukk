import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:ui'; 
import '../services/firestore_service.dart';

// --- BAGIAN UTAMA HALAMAN TAB BUKU ---
class BukuTab extends StatefulWidget {
  final String username;
  final String nisn;

  const BukuTab({super.key, required this.username, required this.nisn});

  @override
  State<BukuTab> createState() => _BukuTabState();
}

class _BukuTabState extends State<BukuTab> {
  late FirestoreService _firestoreService;
  final TextEditingController _searchController = TextEditingController();
  String _searchText = "";

  @override
  void initState() {
    super.initState();
    _firestoreService = FirestoreService();
    // Mendengarkan setiap ketikan di kolom pencarian
    _searchController.addListener(() {
      setState(() {
        _searchText = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Column(
        children: [
          // 1. HEADER PENCARIAN: Input teks untuk memfilter buku
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            color: Colors.white,
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Cari judul, penulis, atau kategori...",
                prefixIcon: const Icon(Icons.search, color: Color(0xFF10B981)),
                filled: true,
                fillColor: const Color(0xFFF1F5F9),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          // 2. LIST BUKU REAL-TIME: Menggunakan StreamBuilder agar data stok update otomatis
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _firestoreService.bukuStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF10B981)));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("Belum ada koleksi buku."));
                }

                // Logika Filter: Menyaring daftar buku berdasarkan input pencarian user
                final filteredBooks = snapshot.data!.where((buku) {
                  final judul = (buku['judul'] ?? "").toString().toLowerCase();
                  final pengarang = (buku['pengarang'] ?? buku['penulis'] ?? "").toString().toLowerCase();
                  final kategori = (buku['kategori'] ?? "").toString().toLowerCase();
                  return judul.contains(_searchText) || pengarang.contains(_searchText) || kategori.contains(_searchText);
                }).toList();

                // Grid View: Menampilkan buku dalam bentuk kotak (card)
                return GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 250,
                    childAspectRatio: 0.55,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: filteredBooks.length,
                  itemBuilder: (context, index) {
                    return _buildModernCard(context, filteredBooks[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET KARTU BUKU: Tampilan satu kotak buku di halaman utama
  Widget _buildModernCard(BuildContext context, Map<String, dynamic> buku) {
    int stok = buku['stok'] ?? 0; // Ambil info stok dari database

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DetailBukuPage(buku: buku, username: widget.username, nisn: widget.nisn),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  // Cover Buku
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      child: _buildBookCover(buku['image']),
                    ),
                  ),
                  // Badge Indikator Stok: Hijau jika tersedia, Merah jika habis
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: stok > 0 ? const Color(0xFF10B981) : Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        stok > 0 ? "Stok: $stok" : "Habis",
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Judul Buku di bawah gambar
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(buku['judul'] ?? "", maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }
}

// --- HALAMAN DETAIL BUKU: Muncul saat kartu buku diklik ---
class DetailBukuPage extends StatelessWidget {
  final Map<String, dynamic> buku;
  final String username;
  final String nisn;

  const DetailBukuPage({super.key, required this.buku, required this.username, required this.nisn});

  // FUNGSI PINJAM: Mengirim data ke Firestore dan mengurangi stok
  Future<void> _prosesPeminjaman(BuildContext context) async {
    // 1. Validasi Stok: Mencegah peminjaman jika stok tiba-tiba 0
    int stokSaatIni = buku['stok'] ?? 0;
    if (stokSaatIni <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Maaf, stok baru saja habis!")));
      return;
    }

    try {
      final firestore = FirebaseFirestore.instance;
      String docId = buku['id'] ?? ""; // Ambil ID Dokumen buku
      
      if (docId.isEmpty) throw "ID Buku tidak valid.";

      // Menjalankan operasi Batch (Semua berhasil atau semua gagal)
      WriteBatch batch = firestore.batch();

      // 2. Simpan Riwayat: Tambah data ke koleksi 'peminjaman'
      DocumentReference pinjamRef = firestore.collection('peminjaman').doc();
      batch.set(pinjamRef, {
        'idBuku': docId,
        'judul': buku['judul'],
        'namaSiswa': username,
        'nisn': nisn,
        'tanggalPinjam': Timestamp.now(),
        'statusAdmin': 'Pending',
        'statusPengembalian': 'Belum Kembali',
        'image': buku['image'],
      });

      // 3. Update Stok: Kurangi jumlah stok di koleksi 'buku' sebanyak 1
      DocumentReference bukuRef = firestore.collection('buku').doc(docId);
      batch.update(bukuRef, {'stok': FieldValue.increment(-1)});

      // Jalankan semua perintah batch
      await batch.commit();

      if (context.mounted) {
        Navigator.pop(context); // Tutup halaman detail
        _showSatisfyingSuccess(context); // Tampilkan pesan berhasil
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal: $e"), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    int stok = buku['stok'] ?? 0;
    bool isTersedia = stok > 0;

    return Scaffold(
      body: Stack(
        children: [
          // Latar Belakang Hijau di bagian atas
          Container(height: 300, color: const Color(0xFF10B981)), 
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 100),
                  // Konten Detail: Judul, Stok, dan Tombol Pinjam
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Info Stok: Berubah warna otomatis tergantung jumlah
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("STOK: $stok", style: TextStyle(fontWeight: FontWeight.bold, color: isTersedia ? Colors.green : Colors.red)),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Text(buku['judul'] ?? "", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 40),
                        
                        // TOMBOL PINJAM: Nonaktif (Grey) jika stok habis
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isTersedia ? const Color(0xFF10B981) : Colors.grey,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            ),
                            onPressed: isTersedia ? () => _prosesPeminjaman(context) : null,
                            child: Text(isTersedia ? "PINJAM SEKARANG" : "STOK HABIS", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// DIALOG BERHASIL: Muncul setelah sukses meminjam
void _showSatisfyingSuccess(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, size: 80, color: Color(0xFF10B981)),
          SizedBox(height: 15),
          Text("BERHASIL!", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          Text("Buku berhasil dipinjam.", textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

// WIDGET COVER BUKU: Menangani tampilan gambar atau placeholder jika gambar kosong
Widget _buildBookCover(String? imageUrl) {
  if (imageUrl == null || imageUrl.isEmpty) {
    return Container(
      color: const Color(0xFFF1F5F9),
      child: const Icon(Icons.book, size: 80, color: Color(0xFF10B981)),
    );
  }
  return Image.network(
    imageUrl,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) => Container(
      color: const Color(0xFFF1F5F9),
      child: const Icon(Icons.book, size: 80, color: Color(0xFF10B981)),
    ),
  );
}