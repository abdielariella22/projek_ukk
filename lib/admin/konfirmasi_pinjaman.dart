import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';

class KonfirmasiPinjamanPage extends StatefulWidget {
  const KonfirmasiPinjamanPage({super.key});

  @override
  State<KonfirmasiPinjamanPage> createState() => _KonfirmasiPinjamanPageState();
}

class _KonfirmasiPinjamanPageState extends State<KonfirmasiPinjamanPage> {
  late FirestoreService _firestoreService;

  @override
  void initState() {
    super.initState();
    _firestoreService = FirestoreService();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: const Text("Persetujuan Pinjaman",
          style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _firestoreService.pinjamanPendingStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF10B981)));
          }

          final docs = snapshot.data ?? [];
          if (docs.isEmpty) {
            return _buildEmptyState("Semua permintaan sudah diproses");
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index];
              final docId = data['docId'] ?? '';
              return _buildAdminCard(docId, data);
            },
          );
        },
      ),
    );
  }

  Widget _buildAdminCard(String docId, Map<String, dynamic> data) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20), 
        side: BorderSide(color: Colors.grey.shade200)
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 50, height: 70,
                  decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
                  child: (data['image'] != null && data['image'] != "") 
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(data['image'], fit: BoxFit.cover),
                        ) 
                      : const Icon(Icons.book, color: Colors.grey),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data['judul'] ?? 'Tanpa Judul', 
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text('Peminjam: ${data['namaSiswa'] ?? "Siswa"}', 
                        style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                      // Kita tampilkan 'nisn' atau 'idSiswa' sebagai cadangan
                      Text('ID/NISN: ${data['nisn'] ?? "-"}' ,
                        style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _updateStatus(docId, 'Ditolak'),
                  icon: const Icon(Icons.close, color: Colors.red),
                  label: const Text("Tolak", style: TextStyle(color: Colors.red)),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981), 
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                  onPressed: () => _updateStatus(docId, 'Disetujui'),
                  icon: const Icon(Icons.check, color: Colors.white, size: 18),
                  label: const Text("Setujui", style: TextStyle(color: Colors.white)),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Future<void> _updateStatus(String docId, String status) async {
    try {
      if (status == 'Disetujui') {
        await _firestoreService.approvePinjaman(docId);
        // Set tanggal kembali dan status pengembalian
        await FirebaseFirestore.instance.collection('peminjaman').doc(docId).update({
          'tanggalKembali': Timestamp.fromDate(DateTime.now().add(const Duration(days: 7))),
          'statusPengembalian': 'Belum Kembali',
        });
      } else if (status == 'Ditolak') {
        await _firestoreService.rejectPinjaman(docId);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Permintaan $status'),
            backgroundColor: status == 'Disetujui' ? Colors.green : Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e')),
      );
    }
  }

  Widget _buildEmptyState(String pesan) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 70, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(pesan, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}