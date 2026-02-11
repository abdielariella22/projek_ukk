import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'tambah_buku.dart';

// --- HALAMAN UTAMA KATALOG ADMIN ---
class KatalogBukuPage extends StatefulWidget {
  const KatalogBukuPage({super.key});

  @override
  State<KatalogBukuPage> createState() => _KatalogBukuPageState();
}

class _KatalogBukuPageState extends State<KatalogBukuPage> {
  @override
  Widget build(BuildContext context) {
    // Menghitung lebar layar untuk menentukan tampilan (Responsive Design)
    final double screenWidth = MediaQuery.of(context).size.width;
    // Jika layar lebih dari 800 pixel, dianggap Desktop/Tablet
    final bool isDesktop = screenWidth > 800;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          'Katalog Perpustakaan (Admin)',
          style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold),
        ),
        actions: [
          // Tombol refresh manual untuk memicu pembangunan ulang UI jika diperlukan
          IconButton(
            onPressed: () => setState(() {}),
            icon: const Icon(Icons.refresh_rounded, color: Colors.purple),
          )
        ],
      ),
      // 1. STREAMBUILDER: Mengambil data dari Firestore secara real-time
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('buku')
            .orderBy('createdAt', descending: true) // Urutkan dari yang terbaru ditambahkan
            .snapshots(),
        builder: (context, snapshot) {
          // Menampilkan loading saat data sedang dijemput
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final docs = snapshot.data?.docs ?? [];
          // Menampilkan pesan jika koleksi di database masih kosong
          if (docs.isEmpty) return const Center(child: Text('Belum ada koleksi buku'));

          // Mengalihkan tampilan berdasarkan jenis perangkat
          return isDesktop ? _buildGridContent(docs) : _buildListContent(docs);
        },
      ),
      // Tombol melayang untuk menambah buku baru
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TambahBukuPage())),
        backgroundColor: const Color(0xFF6366F1),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Tambah Buku', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // 2. TAMPILAN GRID: Untuk layar lebar (Desktop)
  Widget _buildGridContent(List<QueryDocumentSnapshot> docs) {
    return GridView.builder(
      padding: const EdgeInsets.all(24),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 450, // Lebar maksimal satu kotak
        childAspectRatio: 2.2,   // Perbandingan lebar dan tinggi kotak
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
      ),
      itemCount: docs.length,
      itemBuilder: (context, index) => _buildBookCard(docs[index]),
    );
  }

  // 3. TAMPILAN LIST: Untuk layar sempit (Mobile)
  Widget _buildListContent(List<QueryDocumentSnapshot> docs) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: docs.length,
      itemBuilder: (context, index) => _buildBookCard(docs[index]),
    );
  }

  // 4. WIDGET KARTU BUKU: Desain satu item buku
  Widget _buildBookCard(QueryDocumentSnapshot doc) {
    final item = doc.data() as Map<String, dynamic>;
    final String id = doc.id; // Mengambil ID Dokumen unik dari Firestore
    final int stok = item['stok'] ?? 0; // Mengambil nilai stok buku

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Garis dekorasi warna ungu di sisi kiri kartu
              Container(width: 6, color: const Color(0xFF6366F1)),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(item['judul'] ?? 'Tanpa Judul', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(item['pengarang'] ?? item['penulis'] ?? 'Anonim', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                      const SizedBox(height: 8),
                      // BADGE STOK: Indikator stok tersedia atau habis
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: stok > 0 ? Colors.green[50] : Colors.red[50],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Stok: $stok',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: stok > 0 ? Colors.green : Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // --- TOMBOL AKSI CEPAT ADMIN ---
              Row(
                children: [
                  // Fitur Tambah Stok (+1) langsung tanpa buka dialog
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                    tooltip: 'Tambah 1 Stok',
                    onPressed: () => FirebaseFirestore.instance.collection('buku').doc(id).update({
                      'stok': FieldValue.increment(1) // Menggunakan increment agar aman dari bentrokan data
                    }),
                  ),
                  // Tombol buka dialog edit data lengkap
                  IconButton(
                    icon: const Icon(Icons.edit_note_rounded, color: Colors.blue),
                    onPressed: () => _showEditDialog(id, item),
                  ),
                  // Tombol hapus dokumen buku
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                    onPressed: () => _confirmDelete(id, item['judul'] ?? ''),
                  ),
                ],
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }

  // 5. DIALOG EDIT: Muncul untuk mengubah detail buku dan stok secara manual
  void _showEditDialog(String docId, Map<String, dynamic> item) {
    final judulCtrl = TextEditingController(text: item['judul']);
    final pengarangCtrl = TextEditingController(text: item['pengarang'] ?? item['penulis']);
    final kategoriCtrl = TextEditingController(text: item['kategori']);
    final stokCtrl = TextEditingController(text: (item['stok'] ?? '0').toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Update Data & Stok'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildField(judulCtrl, 'Judul Buku', Icons.title),
              _buildField(pengarangCtrl, 'Pengarang', Icons.person),
              _buildField(kategoriCtrl, 'Kategori', Icons.category),
              // Mengaktifkan keyboard angka untuk input stok
              _buildField(stokCtrl, 'Jumlah Stok', Icons.inventory, isNumber: true),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            onPressed: () async {
              // PROSES UPDATE: Mengirim data baru ke Firestore
              await FirebaseFirestore.instance.collection('buku').doc(docId).update({
                'judul': judulCtrl.text,
                'pengarang': pengarangCtrl.text,
                'kategori': kategoriCtrl.text,
                // PENTING: Konversi String kembali ke Integer untuk konsistensi database
                'stok': int.tryParse(stokCtrl.text) ?? 0,
              });
              if (mounted) Navigator.pop(context); // Tutup dialog setelah simpan
            },
            child: const Text('Simpan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // 6. HELPER WIDGET FIELD: Mempermudah pembuatan input di dalam dialog
  Widget _buildField(TextEditingController ctrl, String label, IconData icon, {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  // 7. DIALOG KONFIRMASI HAPUS: Mencegah penghapusan yang tidak disengaja
  void _confirmDelete(String docId, String judul) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Buku?'),
        content: Text('Hapus "$judul" dari katalog?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(
            onPressed: () async {
              // Hapus dokumen secara permanen dari koleksi 'buku'
              await FirebaseFirestore.instance.collection('buku').doc(docId).delete();
              if (mounted) Navigator.pop(context);
            }, 
            child: const Text('Hapus', style: TextStyle(color: Colors.red))
          ),
        ],
      ),
    );
  }
}