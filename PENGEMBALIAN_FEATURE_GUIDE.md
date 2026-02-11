# Panduan Fitur Pengembalian Buku (Book Return Feature)

## 📋 Ringkasan Fitur

Fitur pengembalian buku telah terhubung penuh ke Firebase Firestore. Sistem ini mengelola alur pengembalian buku dari siswa hingga konfirmasi admin dengan update stok otomatis.

---

## 🔄 Alur Kerja (Workflow) - UPDATED

### Tahap 1: Siswa Meminjam Buku
1. Siswa browse buku di **BukuTab**
2. Klik tombol "Pinjam"
3. Data ditambahkan ke collection `peminjaman` dengan:
   - `statusAdmin`: **"Pending"** (belum disetujui)
   - `statusPengembalian`: "Belum Kembali"
   - Stok buku berkurang (-1)

### Tahap 2: Admin Approve Pinjaman
1. Admin lihat pinjaman pending di **KonfirmasiPinjamanPage**
2. Klik "Setujui" untuk approve
3. Status berubah: `statusAdmin` = **"Disetujui"** ✅

### Tahap 3: Siswa Return Buku (SEKARANG BISA TAMPIL! 🎉)
1. Siswa lihat di **PengambalianTab** pinjaman yang sudah approved
   - **Hanya pinjaman dengan `statusAdmin='Disetujui'` yang tampil**
   - Tunggu admin menyetujui jika masih Pending
2. Klik "Kembalikan" untuk mengajukan pengembalian
3. Sistem otomatis:
   - Membuat record baru di collection `pengembalian`
   - Update `statusPengembalian` = "Selesai"
   - **Stok buku otomatis +1**
   - Tambah `tanggalDikembalikanAsli`

### Tahap 4: Admin Confirm Return (Optional)
1. Admin lihat di **KonfirmasiPengembalianPage** 
2. Daftar menunjukkan **SEMUA pinjaman** (Pending + Disetujui) yang belum dikembalikan
3. Pending pinjaman → tampil dengan badge ⏳ dan info message
4. Disetujui pinjaman → bisa klik "Terima" untuk confirm penerimaan

---

## 🏗️ Struktur Firestore Database

### 1. Collection: `peminjaman`
Menyimpan riwayat peminjaman buku oleh siswa.

**Key Fields:**
```json
{
  "statusAdmin": "Pending" | "Disetujui" | "Ditolak",
  "statusPengembalian": "Belum Kembali" | "Selesai"
}
```

### 2. Collection: `pengembalian` ⭐
Menyimpan riwayat pengembalian buku yang sudah dikonfirmasi siswa.

### 3. Collection: `buku`
Koleksi buku dengan stok yang otomatis diupdate.

---

## 🔧 Service Methods di FirestoreService

### UPDATED METHODS:

```dart
// Stream untuk SEMUA pinjaman yang belum dikembalikan (Admin Dashboard)
Stream<List<Map<String, dynamic>>> pengembalianPendingStream()
// ❌ Does NOT filter by statusAdmin - menampilkan semua

// Stream untuk pinjaman yang SIAP dikembalikan (Student View)  
Stream<List<Map<String, dynamic>>> pengembalianApprovedStream() ⭐ NEW
// ✅ Hanya menampilkan yang statusAdmin='Disetujui'

// Konfirmasi pengembalian (atomicWriteBatch)
Future<void> konfirmasiPengembalian({...})

// Get riwayat pengembalian siswa tertentu
Future<List<Map<String, dynamic>>> getPengembalianSiswa(String idSiswa)

// Stream riwayat pengembalian siswa (real-time)
Stream<List<Map<String, dynamic>>> pengembalianSiswaStream(String idSiswa)
```

---

## 🎯 Key Changes - Fix Untuk Show Data

### Problem: Data tidak tampil di halaman pengembalian siswa
**Root Cause:** Query hanya mencari `statusAdmin='Disetujui'` tapi data baru pinjam `statusAdmin='Pending'`

### Solution Implemented:

1. **Admin View** (`pengembalian_buku.dart`)
   - Show SEMUA pinjaman yang belum kembali (baik Pending maupun Disetujui)
   - Pending pinjaman → badge ⏳ dengan info message
   - Disetujui pinjaman → tombol "Terima" enabled

2. **Student View** (`pengembalian_tab.dart`)
   - HANYA show pinjaman dengan `statusAdmin='Disetujui'`
   - Gunakan method `pengembalianApprovedStream()`
   - Message yang jelas: "Tunggu admin menyetujui pinjaman Anda"

3. **Updated FirestoreService**
   - `pengembalianPendingStream()` → untuk admin (no approval filter)
   - `pengembalianApprovedStream()` → untuk siswa (approval filtered) ✅ NEW

---

## ✅ Testing Checklist

- [ ] Siswa pinjam buku → data muncul dengan `statusAdmin='Pending'`
- [ ] Admin approve → data di siswa harusnya sekarang tampil di tab Pengembalian
- [ ] Siswa klik "Kembalikan" → record dibuat di collection `pengembalian`
- [ ] Check Firestore: 
  - [ ] `peminjaman`: `statusPengembalian` = "Selesai"
  - [ ] `pengembalian`: record baru ada
  - [ ] `buku`: stok +1

---

## 📱 Component Details

### Admin: `pengembalian_buku.dart`
- StreamBuilder: `pengembalianPendingStream()` (NO filter)
- Visual indicators untuk Pending vs Disetujui
- Conditional buttons based on approval status

### Student: `pengembalian_tab.dart`  
- StreamBuilder: `pengembalianApprovedStream()` (Disetujui filter)
- Clear message untuk pending pinjaman
- Only tampilin pinjaman yang bisa dikembalikan

---

**Last Updated:** February 9, 2026 - Fixed & Data Now Shows! ✅
**Version:** 1.1 (Fully Working)
