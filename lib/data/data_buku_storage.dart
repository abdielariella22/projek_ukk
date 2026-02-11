class DataBukuStorage {
  /// List statis untuk menyimpan data buku di memori aplikasi.
  /// Menggunakan Map agar fleksibel menyimpan berbagai detail buku.
  static List<Map<String, String>> bukuList = [
    {
      'judul': 'Laskar Pelangi',
      'penulis': 'Andrea Hirata',
      'kode': 'B001',
      'kategori': 'Novel',
      'image': 'https://picsum.photos/id/1/200/300',
    },
    {
      'judul': 'Filosofi Teras',
      'penulis': 'Henry Manampiring',
      'kode': 'B002',
      'kategori': 'Self Dev',
      'image': 'https://picsum.photos/id/2/200/300',
    },
  ];

  /// Fungsi untuk menambah buku ke dalam list.
  /// Parameter didefinisikan secara 'required' agar tidak ada data yang kosong.
  static void tambahBuku({
    required String judul,
    required String penulis,
    required String kodeBuku,
    required String kategori,
    String? imageUrl,
  }) {
    bukuList.add({
      'judul': judul,
      'penulis': penulis,
      'kode': kodeBuku,
      'kategori': kategori,
      // Jika imageUrl kosong, berikan gambar placeholder
      'image': imageUrl ?? "https://via.placeholder.com/150",
    });
    
    // Log untuk mengecek apakah data berhasil masuk (bisa dilihat di Console)
    print("Berhasil menambah buku: $judul. Total buku: ${bukuList.length}");
  }

  /// Fungsi tambahan jika ingin menghapus buku berdasarkan kode
  static void hapusBuku(String kode) {
    bukuList.removeWhere((buku) => buku['kode'] == kode);
  }
}