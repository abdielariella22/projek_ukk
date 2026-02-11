import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class PengambalianTab extends StatefulWidget {
  final String username;
  final String nisn;

  const PengambalianTab({
    super.key,
    required this.username,
    required this.nisn,
  });

  @override
  State<PengambalianTab> createState() => _PengambalianTabState();
}

class _PengambalianTabState extends State<PengambalianTab> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _prosesPengembalian(BuildContext context, String docId, String idBuku, String judulBuku) async {
    try {
      await FirebaseFirestore.instance.collection('peminjaman').doc(docId).update({
        'statusPengembalian': 'Menunggu Verifikasi',
        'waktuRequestKembali': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ Permintaan terkirim! Serahkan buku ke pustakawan."),
            backgroundColor: Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Gagal: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("Status Buku", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF1E293B),
          indicatorColor: const Color(0xFF1E293B),
          tabs: const [
            Tab(text: "Harus Kembali"),
            Tab(text: "Riwayat Selesai"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPeminjamanList(isHistory: false),
          _buildPeminjamanList(isHistory: true),
        ],
      ),
    );
  }

  Widget _buildPeminjamanList({required bool isHistory}) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('peminjaman')
          .where('nisn', isEqualTo: widget.nisn)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState(message: 'Belum ada data buku');
        }

        // FILTER LOGIC (konsisten dengan FirestoreService konfirmasi)
        final docs = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final status = (data['statusPengembalian'] ?? '').toString().toLowerCase();

          if (isHistory) {
            return status == 'selesai'; // Menampilkan yang sudah dikonfirmasi admin
          } else {
            return status != 'selesai'; // Menampilkan yang dipinjam & sedang verifikasi
          }
        }).toList();

        if (docs.isEmpty) {
          return _buildEmptyState(message: isHistory ? 'Belum ada riwayat pengembalian' : 'Semua buku telah dikembalikan');
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final docId = docs[index].id;
            final statusKembali = data['statusPengembalian'] ?? 'Belum Kembali';
            final bool isWaitingVerify = statusKembali == 'Menunggu Verifikasi';
            final bool isApproved = (data['statusAdmin'] ?? '').toString().toLowerCase() == 'disetujui';

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
              ),
              child: ExpansionTile(
                leading: Icon(
                  isHistory ? Icons.check_circle : Icons.menu_book_rounded,
                  color: isHistory ? Colors.green : (isWaitingVerify ? Colors.orange : Colors.blueGrey),
                ),
                title: Text(data['judul'] ?? 'Buku', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                      isHistory ? "Buku telah sukses dikembalikan pada: ${data['tanggalDikembalikanAsli'] != null ? DateFormat('dd MMM yyyy').format((data['tanggalDikembalikanAsli'] as Timestamp).toDate()) : '-'}" 
                      : (isWaitingVerify ? "⏳ Menunggu Verifikasi" : "Status: $statusKembali"),
                  style: TextStyle(fontSize: 12, color: isHistory ? Colors.green : (isWaitingVerify ? Colors.orange : Colors.grey)),
                ),
                children: [
                  if (!isHistory) // Tombol hanya muncul di tab "Harus Kembali"
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          _buildInfoRow(Icons.event, "Batas Kembali", 
                            data['tanggalKembali'] != null ? DateFormat('dd MMM yyyy').format((data['tanggalKembali'] as Timestamp).toDate()) : "-"),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: (isApproved && !isWaitingVerify) ? const Color(0xFF1E293B) : Colors.grey[400],
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: (isApproved && !isWaitingVerify) 
                                ? () => _showKonfirmasiDialog(context, docId, data['idBuku'] ?? '', data['judul'] ?? '') 
                                : null,
                              child: Text(isWaitingVerify ? "Mohon Tunggu..." : "Ajukan Pengembalian Sekarang"),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- WIDGET HELPER ---
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 8),
        Text("$label: ", style: const TextStyle(color: Colors.grey, fontSize: 13)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }

  void _showKonfirmasiDialog(BuildContext context, String docId, String idBuku, String judul) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi"),
        content: Text("Apakah Anda yakin ingin mengembalikan '$judul'?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(onPressed: () => _prosesPengembalian(context, docId, idBuku, judul), child: const Text("Ya")),
        ],
      ),
    );
  }

  Widget _buildEmptyState({String? message}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 60, color: Colors.grey[300]),
          const SizedBox(height: 10),
          Text(message ?? "", style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}