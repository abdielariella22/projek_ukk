import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';

class DaftarSiswaPage extends StatefulWidget {
  const DaftarSiswaPage({super.key});

  @override
  State<DaftarSiswaPage> createState() => _DaftarSiswaPageState();
}

class _DaftarSiswaPageState extends State<DaftarSiswaPage> {
  late FirestoreService _firestoreService;
  // --- TAMBAHAN VARIABEL SEARCH ---
  final TextEditingController _searchController = TextEditingController();
  String _searchText = "";

  @override
  void initState() {
    super.initState();
    _firestoreService = FirestoreService();
    // Mendengarkan perubahan pada kolom pencarian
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

  // --- FUNGSI HAPUS DENGAN KONFIRMASI (TETAP SAMA) ---
  void _confirmDelete(String docId, String namaSiswa) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Anggota?'),
        content: Text('Apakah Anda yakin ingin menghapus data "$namaSiswa"? Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              try {
                await FirebaseFirestore.instance.collection('siswa').doc(docId).delete();
                if (!mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Data siswa berhasil dihapus')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Gagal menghapus: $e')),
                );
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // --- FUNGSI FORM (CREATE & UPDATE - TETAP SAMA) ---
  void _showSiswaForm({String? docId, Map<String, dynamic>? currentData}) {
    final nameController = TextEditingController(text: currentData?['nama']);
    final nisnController = TextEditingController(text: currentData?['nisn']);
    final emailController = TextEditingController(text: currentData?['email']);
    final passwordController = TextEditingController(text: currentData?['password'] ?? 'siswa123');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(docId == null ? 'Daftarkan Siswa Baru' : 'Edit Data Siswa'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Nama Lengkap')),
              TextField(controller: nisnController, decoration: const InputDecoration(labelText: 'NISN (Untuk Login)')),
              TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email')),
              TextField(controller: passwordController, decoration: const InputDecoration(labelText: 'Password Default')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final nama = nameController.text.trim();
              final nisn = nisnController.text.trim();
              final email = emailController.text.trim();
              final password = passwordController.text.trim();

              if (nama.isEmpty || nisn.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Nama dan NISN wajib diisi')),
                );
                return;
              }

              try {
                if (docId == null) {
                  final id = FirebaseFirestore.instance.collection('siswa').doc().id;
                  await _firestoreService.tambahSiswa(
                    idSiswa: id,
                    nama: nama,
                    email: email,
                    kelas: '',
                    nisn: nisn,
                    password: password,
                    role: 'siswa',
                  );
                } else {
                  await FirebaseFirestore.instance.collection('siswa').doc(docId).update({
                    'nama': nama,
                    'nisn': nisn,
                    'email': email,
                    'password': password,
                  });
                }
                if (!mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Data siswa berhasil disimpan')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Gagal menyimpan: $e')),
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengelolaan Anggota'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
        // --- TAMBAHAN: INPUT SEARCH DI APPBAR ---
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Cari nama atau NISN...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('siswa').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Belum ada siswa yang didaftarkan."));
          }
          
          // --- TAMBAHAN: LOGIKA FILTERING ---
          final docs = snapshot.data!.docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final nama = (data['nama'] ?? "").toString().toLowerCase();
            final nisn = (data['nisn'] ?? "").toString().toLowerCase();
            return nama.contains(_searchText) || nisn.contains(_searchText);
          }).toList();

          if (docs.isEmpty) {
            return const Center(child: Text("Siswa tidak ditemukan."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final id = docs[index].id;

              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: Colors.green.shade100,
                    child: Text(data['nama'][0].toUpperCase(), style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                  ),
                  title: Text(data['nama'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('NISN: ${data['nisn']}\nPass: ${data['password']}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_note_rounded, color: Colors.blue),
                        onPressed: () => _showSiswaForm(docId: id, currentData: data),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_sweep_rounded, color: Colors.red),
                        onPressed: () => _confirmDelete(id, data['nama']),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showSiswaForm(),
        backgroundColor: const Color(0xFF2E7D32),
        icon: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white),
        label: const Text("Daftar Siswa", style: TextStyle(color: Colors.white)),
      ),
    );
  }
}