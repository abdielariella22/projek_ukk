class DataSiswa {
  final String username;
  final String email;
  final String nisn;
  final String password;

  DataSiswa({
    required this.username,
    required this.email,
    required this.nisn,
    required this.password,
  });
}

class DataSiswaStorage {
  static final List<DataSiswa> _siswaList = [];

  /// TAMBAH SISWA (saat daftar)
  static void addSiswa({
    required String username,
    required String email,
    required String nisn,
    required String password,
  }) {
    _siswaList.add(
      DataSiswa(
        username: username,
        email: email,
        nisn: nisn,
        password: password,
      ),
    );
  }

  /// CEK LOGIN SISWA
  static bool isUserExist(String username, String password) {
    return _siswaList.any(
      (siswa) =>
          siswa.username == username && siswa.password == password,
    );
  }

  /// AMBIL DATA SISWA BERDASARKAN USERNAME
  static DataSiswa? getSiswa(String username) {
    try {
      return _siswaList.firstWhere(
        (siswa) => siswa.username == username,
      );
    } catch (e) {
      return null;
    }
  }

  /// AMBIL SEMUA DATA SISWA (UNTUK ADMIN)
  static List<DataSiswa> getAllSiswa() {
    return _siswaList;
  }
}
