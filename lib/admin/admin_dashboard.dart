import 'package:flutter/material.dart';
import 'package:latihan/admin/daftar_siswa.dart';
import 'package:latihan/admin/konfirmasi_pinjaman.dart';
import 'package:latihan/admin/tambah_buku.dart';
import 'package:latihan/admin/pengembalian_buku.dart';
import 'package:latihan/admin/katalog_buku.dart';
import 'package:latihan/admin/settings_page.dart'; // Import halaman setting baru

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0; // 0 untuk Dashboard, 1 untuk Settings

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isMobile = constraints.maxWidth < 800;

        return Scaffold(
          backgroundColor: const Color(0xFFF1F5F9),
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.white,
            title: const Text(
              'Admin Central Panel',
              style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w800),
            ),
            actions: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.logout_rounded, color: Colors.red),
              ),
            ],
          ),
          body: Row(
            children: [
              if (!isMobile) _buildSidebar(),
              Expanded(
                child: IndexedStack(
                  index: _selectedIndex,
                          children: [
                            _buildMainDashboard(context, isMobile), // Konten Index 0
                            const SettingsPage(), // Konten Index 1
                          ],
                ),
              ),
            ],
          ),
          // Tambahkan BottomNavigationBar khusus mobile agar navigasi tetap ada
          bottomNavigationBar: isMobile 
            ? BottomNavigationBar(
                currentIndex: _selectedIndex,
                onTap: (index) => setState(() => _selectedIndex = index),
                items: const [
                  BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Home'),
                  BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
                ],
              )
            : null,
        );
      },
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 250,
      color: Colors.white,
      child: Column(
        children: [
          const SizedBox(height: 20),
          _sidebarItem(0, Icons.dashboard, 'Dashboard'),
          _sidebarItem(1, Icons.settings, 'Settings'),
        ],
      ),
    );
  }

  Widget _sidebarItem(int index, IconData icon, String title) {
    bool isSelected = _selectedIndex == index;
    return ListTile(
      selected: isSelected,
      selectedTileColor: Colors.blue.withOpacity(0.1),
      leading: Icon(icon, color: isSelected ? Colors.blue : Colors.grey),
      title: Text(title, style: TextStyle(color: isSelected ? Colors.blue : Colors.black, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      onTap: () => setState(() => _selectedIndex = index),
    );
  }

  Widget _buildMainDashboard(BuildContext context, bool isMobile) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Selamat Datang, Admin',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 32),
          _buildMenuGrid(context, isMobile),
        ],
      ),
    );
  }

  Widget _buildMenuGrid(BuildContext context, bool isMobile) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: isMobile ? 2 : 5,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        _menuCard(context, Icons.people, 'Daftar Siswa', Colors.indigo, const DaftarSiswaPage()),
        _menuCard(context, Icons.add_box, 'Tambah Buku', Colors.teal, const TambahBukuPage()),
        _menuCard(context, Icons.library_books, 'Katalog Buku', Colors.purple, const KatalogBukuPage()),
        _menuCard(context, Icons.fact_check_rounded, 'Konfirmasi', Colors.amber[800]!, const KonfirmasiPinjamanPage()),
        _menuCard(context, Icons.assignment_return, 'Pengembalian', Colors.orange, const KonfirmasiPengembalianPage()),
      ],
    );
  }

  Widget _menuCard(BuildContext context, IconData icon, String title, Color color, Widget page) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white, 
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}