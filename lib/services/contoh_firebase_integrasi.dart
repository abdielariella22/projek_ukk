import 'package:flutter/material.dart';
import 'package:latihan/services/firebase_database_service.dart';

class ContohFirebaseIntegrasi extends StatefulWidget {
  const ContohFirebaseIntegrasi({super.key});

  @override
  State<ContohFirebaseIntegrasi> createState() =>
      _ContohFirebaseIntegrasiState();
}

class _ContohFirebaseIntegrasiState extends State<ContohFirebaseIntegrasi> {
  late FirebaseDatabaseService _dbService;
  List<Map<String, dynamic>> pinjamanList = [];
  bool loading = false;

  // --- TAMBAHAN UNTUK FITUR SEARCH ---
  final TextEditingController _searchController = TextEditingController();
  String _searchText = "";

  @override
  void initState() {
    super.initState();
    _dbService = FirebaseDatabaseService();
    
    // Listen perubahan pada text field search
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

  // ============ FETCH DATA (One-time) ============
  void ambilSemuaPinjaman() async {
    setState(() => loading = true);
    try {
      final data = await _dbService.semuaPinjaman();
      setState(() => pinjamanList = data);
    } catch (e) {
      debugPrint('Error: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Search Integration'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // ============ INPUT SEARCH (STIKY AT TOP) ============
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Cari Judul Buku atau Nama Siswa...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchText.isNotEmpty 
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => _searchController.clear(),
                    ) 
                  : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Data Real-Time Terfilter:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),

                  // ============ REALTIME LISTENING DENGAN FILTER ============
                  StreamBuilder<List<Map<String, dynamic>>>(
                    stream: _dbService.pinjamanStream(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (snapshot.hasError) return Text('Error: ${snapshot.error}');

                      final allData = snapshot.data ?? [];
                      
                      // --- LOGIKA FILTERING ---
                      final filteredData = allData.where((item) {
                        final judul = (item['judulBuku'] ?? '').toString().toLowerCase();
                        final siswa = (item['namaSiswa'] ?? '').toString().toLowerCase();
                        return judul.contains(_searchText) || siswa.contains(_searchText);
                      }).toList();

                      if (filteredData.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(_searchText.isEmpty 
                              ? 'Belum ada data' 
                              : 'Hasil pencarian "$_searchText" tidak ditemukan'),
                          ),
                        );
                      }

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredData.length,
                        itemBuilder: (context, index) {
                          final pinjaman = filteredData[index];
                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: const CircleAvatar(child: Icon(Icons.book)),
                              title: Text(
                                pinjaman['judulBuku'] ?? 'Untitled',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text('Siswa: ${pinjaman['namaSiswa']}'),
                              trailing: Icon(
                                Icons.circle, 
                                size: 12, 
                                color: pinjaman['status'] == 'dipinjam' ? Colors.orange : Colors.green
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}