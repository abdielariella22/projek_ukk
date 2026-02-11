import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class TambahBukuPage extends StatefulWidget {
  const TambahBukuPage({super.key});

  @override
  State<TambahBukuPage> createState() => _TambahBukuPageState();
}

class _TambahBukuPageState extends State<TambahBukuPage> {
  final judulC = TextEditingController();
  final penulisC = TextEditingController();
  final kodeC = TextEditingController();
  final imageC = TextEditingController();
  
  String? kategoriTerpilih;
  final List<String> daftarKategori = [
    'Fiksi', 'Non-Fiksi', 'Sains', 'Teknologi', 'Sejarah', 'Komik', 'Religi'
  ];

  // Gunakan variabel ini untuk memantau perubahan URL secara real-time
  String previewImage = "";
  late FirestoreService _firestoreService;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _firestoreService = FirestoreService();
    // Tambahkan listener agar saat mengetik, preview langsung update tanpa delay
    imageC.addListener(() {
      setState(() {
        previewImage = imageC.text.trim();
      });
    });
  }

  @override
  void dispose() {
    judulC.dispose();
    penulisC.dispose();
    kodeC.dispose();
    imageC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 800;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Input Buku Baru', 
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? screenWidth * 0.1 : 20, 
                  vertical: 20
                ),
                child: Column(
                  children: [
                    Container(
                      constraints: const BoxConstraints(maxWidth: 900),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.98),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 40,
                            offset: const Offset(0, 20),
                          )
                        ],
                      ),
                      child: isDesktop 
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 2, child: _buildPreviewSide()),
                              const VerticalDivider(width: 1),
                              Expanded(flex: 3, child: _buildFormSide()),
                            ],
                          )
                        : Column(
                            children: [
                              _buildPreviewSide(),
                              _buildFormSide(),
                            ],
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewSide() {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          const Text("Cover Buku", 
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 20),
          Hero(
            tag: 'book_cover',
            child: Container(
              height: 250,
              width: 180,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.grey[100],
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 8))
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: previewImage.isEmpty
                    ? const Center(child: Icon(Icons.image_outlined, size: 50, color: Colors.grey))
                    : Image.network(
                        previewImage,
                        key: ValueKey(previewImage), // PENTING: Memaksa reload saat URL berubah
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[200],
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.broken_image_outlined, size: 40, color: Colors.redAccent),
                                SizedBox(height: 8),
                                Text("Link Error/Salah", style: TextStyle(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                          );
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                        },
                      ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(judulC.text.isEmpty ? "Judul Buku" : judulC.text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.blueGrey)),
        ],
      ),
    );
  }

  Widget _buildFormSide() {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _input(judulC, 'Judul Lengkap', Icons.menu_book_rounded),
          _input(penulisC, 'Nama Penulis', Icons.person_rounded),
          _input(
            imageC, 
            'URL Gambar (Wajib Direct Link)', 
            Icons.link_rounded,
            hint: "Contoh: https://site.com/gambar.jpg",
          ),
          const SizedBox(height: 8),
          LayoutBuilder(builder: (context, constraints) {
            if (constraints.maxWidth > 400) {
              return Row(
                children: [
                  Expanded(child: _input(kodeC, 'Kode Buku', Icons.qr_code_rounded)),
                  const SizedBox(width: 16),
                  Expanded(child: _dropdownKategori()),
                ],
              );
            } else {
              return Column(
                children: [
                  _input(kodeC, 'Kode Buku', Icons.qr_code_rounded),
                  _dropdownKategori(),
                ],
              );
            }
          }),
          const SizedBox(height: 40),
          _buildSubmitButton(),
        ],
      ),
    );
  }

  Widget _dropdownKategori() {
    return DropdownButtonFormField<String>(
      value: kategoriTerpilih,
      isExpanded: true,
      decoration: _inputDecoration('Kategori', Icons.category_rounded),
      items: daftarKategori.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
      onChanged: (val) => setState(() => kategoriTerpilih = val),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFF64748B)),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey.shade100)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.blue, width: 2)),
    );
  }

  Widget _input(TextEditingController c, String label, IconData icon, {String? hint, Function(String)? onChanged}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextField(
        controller: c,
        onChanged: (val) {
          if (onChanged != null) onChanged(val);
          setState(() {}); 
        },
        decoration: _inputDecoration(label, icon, hint: hint),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF3B82F6)]),
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        onPressed: _isLoading ? null : _simpanBuku,
        child: _isLoading 
          ? const CircularProgressIndicator(color: Colors.white) 
          : const Text('SIMPAN BUKU', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }

  Future<void> _simpanBuku() async {
    if (judulC.text.isEmpty || kodeC.text.isEmpty || kategoriTerpilih == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lengkapi Judul, Kode, dan Kategori!"), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _firestoreService.tambahBuku(
        idBuku: kodeC.text.trim(),
        judul: judulC.text.trim(),
        pengarang: penulisC.text.trim(),
        penerbit: 'Unknown',
        kategori: kategoriTerpilih!,
        stok: 5,
        image: imageC.text.trim().isEmpty ? "https://via.placeholder.com/150" : imageC.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Berhasil ditambahkan!"), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}