import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class KonfirmasiPengembalianPage extends StatefulWidget {
  const KonfirmasiPengembalianPage({super.key});

  @override
  State<KonfirmasiPengembalianPage> createState() => _KonfirmasiPengembalianPageState();
}

class _KonfirmasiPengembalianPageState extends State<KonfirmasiPengembalianPage> {
  late FirestoreService _firestoreService;

  @override
  void initState() {
    super.initState();
    _firestoreService = FirestoreService();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Konfirmasi Buku Kembali", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _firestoreService.pengembalianPendingStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data ?? [];
          if (docs.isEmpty) {
            return const Center(
              child: Text("Belum ada permintaan pengembalian buku", style: TextStyle(color: Colors.grey)),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index];
              final String docId = data['docId'] ?? '';
              final String idBuku = data['idBuku'] ?? '';

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE2E8F0), 
                    child: Icon(Icons.assignment_return, color: Colors.blue)
                  ),
                  title: Text(data['judul'] ?? 'Judul Tidak Ada', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("Peminjam: ${data['namaSiswa']}"),
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    // SEKARANG MEMANGGIL DIALOG DULU, BUKAN LANGSUNG PROSES
                    onPressed: () => _showKonfirmasiCetakDialog(context, docId, idBuku, data),
                    child: const Text("Cetak PDF", style: TextStyle(color: Colors.white)),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // --- POP UP BARU: KONFIRMASI SEBELUM PROSES & CETAK ---
  void _showKonfirmasiCetakDialog(BuildContext context, String docId, String idBuku, Map<String, dynamic> data) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Row(
            children: [
              Icon(Icons.print, color: Colors.blue),
              SizedBox(width: 10),
              Text("Konfirmasi Cetak"),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Apakah Anda ingin memproses pengembalian ini dan mencetak bukti PDF?"),
              const SizedBox(height: 15),
              Text("Buku: ${data['judul']}", style: const TextStyle(fontWeight: FontWeight.bold)),
              Text("Siswa: ${data['namaSiswa']}"),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Batal", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                Navigator.of(context).pop(); // Tutup dialog
                _prosesTerimaBukuDanCetakPDF(context, docId, idBuku, data);
              },
              child: const Text("Ya, Terima & Cetak", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // FUNGSI UNTUK MENYELESAIKAN PENGEMBALIAN DAN CETAK PDF
  Future<void> _prosesTerimaBukuDanCetakPDF(BuildContext context, String docId, String idBuku, Map<String, dynamic> data) async {
    try {
      // 1. Update status di Firestore
      await _firestoreService.konfirmasiPengembalian(
        docIdPeminjaman: docId,
        idBuku: idBuku,
        judulBuku: data['judul'] ?? '',
        namaSiswa: data['namaSiswa'] ?? '',
        nisn: data['nisn'] ?? '',
      );

      if (context.mounted) {
        // Notifikasi sukses pengembalian
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 10),
                Text("✅ Buku berhasil dikembalikan!"),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );

        // Tunggu sebentar sebelum notifikasi cetak
        await Future.delayed(const Duration(milliseconds: 500));

        // Notifikasi proses cetak
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.print, color: Colors.white),
                  SizedBox(width: 10),
                  Text("🖨️ Mencetak bukti pengembalian..."),
                ],
              ),
              backgroundColor: Colors.blue,
              behavior: SnackBarBehavior.floating,
              duration: Duration(seconds: 3),
            ),
          );
        }

        // 2. Generate dan cetak PDF otomatis
        await _generateAndPrintPDF(data);

        // Notifikasi cetak selesai
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.done_all, color: Colors.white),
                  SizedBox(width: 10),
                  Text("🎉 Bukti pengembalian berhasil dicetak!"),
                ],
              ),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(child: Text("❌ Gagal: $e")),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }



  // FUNGSI UNTUK GENERATE DAN PRINT PDF
  Future<void> _generateAndPrintPDF(Map<String, dynamic> data) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5, // Ukuran lebih pas untuk bukti
        build: (pw.Context context) => pw.Padding(
          padding: const pw.EdgeInsets.all(20),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Column(children: [
                  pw.Text('BUKTI PENGEMBALIAN BUKU',
                      style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                  pw.Text('Perpustakaan Digital Sekolah', style: const pw.TextStyle(fontSize: 12)),
                  pw.Divider(),
                ]),
              ),
              pw.SizedBox(height: 20),
              pw.Text('ID Transaksi: ${DateTime.now().millisecondsSinceEpoch}'),
              pw.Text('Tanggal: ${DateFormat('dd MMMM yyyy HH:mm').format(DateTime.now())}'),
              pw.SizedBox(height: 15),
              pw.Text('Nama Siswa : ${data['namaSiswa'] ?? '-'}'),
              pw.Text('NISN       : ${data['nisn'] ?? '-'}'),
              pw.SizedBox(height: 10),
              pw.Text('Judul Buku : ${data['judul'] ?? '-'}'),
              pw.Text('ID Buku    : ${data['idBuku'] ?? '-'}'),
              pw.SizedBox(height: 20),
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(border: pw.Border.all()),
                child: pw.Center(child: pw.Text('STATUS: TELAH DIKEMBALIKAN')),
              ),
              pw.Spacer(),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Column(children: [
                  pw.Text('Petugas Perpustakaan,'),
                  pw.SizedBox(height: 40),
                  pw.Text('( ____________________ )'),
                ]),
              ),
            ],
          ),
        ),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }
}