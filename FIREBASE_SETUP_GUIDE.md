# 📚 Panduan Setup Firebase untuk E-Library

## Step-by-step Setup

### 1️⃣ Download File Konfigurasi Firebase

#### **Untuk Android (google-services.json):**
1. Buka [Firebase Console](https://console.firebase.google.com)
2. Pilih project Anda → "latihan"
3. Klik ⚙️ **Project Settings** (icon gear di atas)
4. Tab **Your apps** → cari app dengan package name `com.example.latihan`
5. Klik **google-services.json** → Download
6. Copy file ke: `android/app/google-services.json`

#### **Untuk iOS (GoogleService-Info.plist):**
1. Di Firebase Console, di tab **Your apps** cari app iOS
2. Klik **GoogleService-Info.plist** → Download
3. Buka file manager, navigate ke: `ios/Runner/`
4. Copy GoogleService-Info.plist ke sana
5. Buka Xcode: `open ios/Runner.xcworkspace`
6. Di Xcode, drag file GoogleService-Info.plist ke folder Runner
7. Pastikan checkbox **Copy items if needed** ter-check

### 2️⃣ Setup Firebase Database Rules

1. Buka [Firebase Console](https://console.firebase.google.com)
2. Pilih project → **Realtime Database**
3. Tab **Rules**
4. Ganti semua isi dengan:

```json
{
  "rules": {
    "pinjaman": {
      ".read": true,
      ".write": true,
      ".indexOn": ["idSiswa", "status", "timestamp"]
    },
    "buku": {
      ".read": true,
      ".write": true,
      ".indexOn": ["kategori", "judul"]
    },
    "siswa": {
      ".read": true,
      ".write": true,
      ".indexOn": ["nama", "kelas"]
    }
  }
}
```

5. Klik **Publish** (warning akan muncul, tapi OK untuk development)

### 3️⃣ Verify Setup

Jalankan aplikasi dan test koneksi:

```bash
# Terminal di folder project
cd c:\lat_ukk\latihan\latihan

# Clean build
flutter clean
flutter pub get

# Run
flutter run
```

Jika Anda melihat screen Firebase Test, klik **Start Test** untuk verify koneksi.

### 4️⃣ Cara Menggunakan Firebase di Aplikasi

#### **Import Service:**
```dart
import 'package:latihan/services/firebase_database_service.dart';

final dbService = FirebaseDatabaseService();
```

#### **Contoh: Ambil semua pinjaman siswa**
```dart
final pinjamanList = await dbService.pinjamanSiswa('SIS001');
```

#### **Contoh: Dengarkan pinjaman real-time**
```dart
StreamBuilder<List<Map<String, dynamic>>>(
  stream: dbService.pinjamanSiswaStream('SIS001'),
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      return ListView(
        children: snapshot.data!.map((pinjaman) {
          return ListTile(
            title: Text(pinjaman['judulBuku']),
            subtitle: Text(pinjaman['namaSiswa']),
          );
        }).toList(),
      );
    }
    return CircularProgressIndicator();
  },
)
```

#### **Contoh: Tambah pinjaman baru**
```dart
await dbService.tambahPinjaman(
  idPinjaman: 'PJM001',
  idSiswa: 'SIS001',
  namaSiswa: 'Ahmad Rifki',
  idBuku: 'BK001',
  judulBuku: 'Flutter Guide',
  pengarang: 'John Doe',
  tanggalPinjam: DateTime.now(),
  tanggalKembali: DateTime.now().add(Duration(days: 7)),
);
```

### 5️⃣ Troubleshooting

| Error | Solusi |
|-------|--------|
| **Permission denied** | Periksa Firebase Rules, pastikan rules sudah di-publish |
| **App not connected** | Download google-services.json & GoogleService-Info.plist lagi |
| **Timeout error** | Periksa internet connection, atau coba firebase emulator |
| **Build failed Android** | Jalankan `flutter clean` lalu `flutter pub get` |

### 6️⃣ Optional: Firebase Emulator (untuk development offline)

```bash
npm install -g firebase-tools
firebase emulator:start --only database
```

Ubah Firebase reference ke emulator:
```dart
FirebaseDatabase.instance.useDatabaseEmulator('localhost', 9000);
```

---

**Butuh bantuan?** Buka terminal dan jalankan:
```bash
flutter doctor -v
```

Untuk melihat status dependencies Anda.
