import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class PinjamanTab extends StatelessWidget {
  final String nisn;

  const PinjamanTab({super.key, required this.nisn});

  // FUNGSI UNTUK MENGHAPUS DATA
  Future<void> _hapusPinjaman(BuildContext context, String docId) async {
    try {
      await FirebaseFirestore.instance.collection('peminjaman').doc(docId).delete();
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Data pinjaman berhasil dihapus")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal menghapus: $e")),
      );
    }
  }

  void _showDetailSheet(BuildContext context, Map<String, dynamic> data, String docId) {
    String formatTanggal(dynamic date) {
      if (date == null) return "Belum diatur";
      return DateFormat('dd MMMM yyyy').format((date as Timestamp).toDate());
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.all(28),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
            ),
            const SizedBox(height: 24),
            const Text("Detail Peminjaman", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Divider(height: 32),
            
            _buildDetailRow("Nama Pengguna", data['namaSiswa'] ?? "Tidak diketahui"),
            _buildDetailRow("Judul Buku", data['judul'] ?? "-"),
            _buildDetailRow("Status", data['statusAdmin'] ?? "Pending", isStatus: true),
            _buildDetailRow("Tanggal Pinjam", formatTanggal(data['tanggalPinjam'])),
            _buildDetailRow("Batas Kembali", formatTanggal(data['tanggalKembali'])),
            
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[50],
                  foregroundColor: Colors.red,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Colors.red, width: 0.5)),
                ),
                onPressed: () => _showKonfirmasiHapus(context, docId),
                icon: const Icon(Icons.delete_outline),
                label: const Text("Hapus Riwayat Pinjaman", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _showKonfirmasiHapus(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Data?"),
        content: const Text("Data pinjaman ini akan dihapus permanen dari riwayat Anda."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          TextButton(
            onPressed: () => _hapusPinjaman(context, docId), 
            child: const Text("Ya, Hapus", style: TextStyle(color: Colors.red))
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isStatus = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          isStatus 
            ? _buildStatusBadge(value)
            : Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('peminjaman')
            .where('nisn', isEqualTo: nisn) // DISAMAKAN: Pakai 'nisn' bukan 'idSiswa'
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}"));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF10B981)));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return _buildEmptyState();

          final docs = snapshot.data!.docs;
          
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              return GestureDetector(
                onTap: () => _showDetailSheet(context, data, doc.id),
                child: _buildPinjamanCard(context, data, doc.id),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildPinjamanCard(BuildContext context, Map<String, dynamic> data, String docId) {
    // DISAMAKAN: Pastikan default value adalah 'Pending'
    String status = data['statusAdmin'] ?? 'Pending';
    
    DateTime? tglKembali = data['tanggalKembali'] != null 
        ? (data['tanggalKembali'] as Timestamp).toDate() 
        : null;

    int? sisaHari;
    if (tglKembali != null) {
      sisaHari = tglKembali.difference(DateTime.now()).inDays;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 4))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 90,
                color: Colors.grey[100],
                child: data['image'] != null && data['image'].toString().isNotEmpty
                    ? Image.network(data['image'], fit: BoxFit.cover)
                    : const Icon(Icons.book_rounded, color: Colors.grey, size: 30),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStatusBadge(status),
                      const SizedBox(height: 8),
                      Text(data['judul'] ?? 'No Title', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 4),
                      Text("Siswa: ${data['namaSiswa'] ?? '-'}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      const Spacer(),
                      if (tglKembali != null && sisaHari != null)
                        Row(
                          children: [
                            Icon(Icons.timer_outlined, size: 12, color: sisaHari < 0 ? Colors.red : Colors.orange),
                            const SizedBox(width: 4),
                            Text(
                              sisaHari < 0 ? "Terlambat" : "Sisa $sisaHari hari", 
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: sisaHari < 0 ? Colors.red : Colors.orange)
                            ),
                          ],
                        )
                      else
                        const Text("Menunggu verifikasi admin", style: TextStyle(fontSize: 11, color: Colors.blueGrey, fontStyle: FontStyle.italic)),
                    ],
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color = status.toLowerCase() == 'disetujui' ? const Color(0xFF10B981) : (status.toLowerCase() == 'ditolak' ? Colors.red : Colors.orange);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(status.toUpperCase(), style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.auto_stories_outlined, size: 70, color: Colors.grey[200]),
          const SizedBox(height: 16),
          const Text("Belum ada buku dipinjam", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}