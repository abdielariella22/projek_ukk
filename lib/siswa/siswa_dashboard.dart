import 'package:flutter/material.dart';
import 'akun_tab.dart';
import 'buku_tab.dart';
import 'pinjaman_tab.dart';
import 'pengembalian_tab.dart';

class StudentDashboardPage extends StatefulWidget {
  final String username;
  final String email;
  final String nisn;

  const StudentDashboardPage({
    super.key,
    required this.username,
    required this.email,
    required this.nisn,
  });

  @override
  State<StudentDashboardPage> createState() => _StudentDashboardPageState();
}

class _StudentDashboardPageState extends State<StudentDashboardPage> {
  int _currentIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      AkunTab(username: widget.username, email: widget.email, nisn: widget.nisn),
      BukuTab(username: widget.username, nisn: widget.nisn),
      PinjamanTab(nisn: widget.nisn),
      PengambalianTab(username: widget.username, nisn: widget.nisn),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isWideScreen = constraints.maxWidth > 800;

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.white,
            // Menghapus tombol back otomatis
            automaticallyImplyLeading: false, 
            
            title: Text(
              isWideScreen ? 'Portal Siswa - Perpustakaan Digital' : 'Dashboard',
              style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
            ),
            centerTitle: !isWideScreen,
            actions: [
              if (isWideScreen) 
                Padding(
                  padding: const EdgeInsets.only(right: 20), // Memberi jarak di pojok kanan
                  child: Chip(
                    avatar: const Icon(Icons.circle, size: 10, color: Colors.green),
                    label: Text(widget.username),
                    backgroundColor: Colors.grey[100],
                    side: BorderSide.none,
                  ),
                ),
            ],
          ),
          body: Row(
            children: [
              if (isWideScreen) _buildNavigationRail(),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _pages[_currentIndex],
                ),
              ),
            ],
          ),
          bottomNavigationBar: isWideScreen ? null : _buildBottomNavBar(),
        );
      },
    );
  }

  Widget _buildNavigationRail() {
    return NavigationRail(
      selectedIndex: _currentIndex,
      onDestinationSelected: (index) => setState(() => _currentIndex = index),
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xFFE8F5E9),
      labelType: NavigationRailLabelType.all,
      destinations: const [
        NavigationRailDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: Text('Profil')),
        NavigationRailDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: Text('Buku')),
        NavigationRailDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment), label: Text('Pinjaman')),
        NavigationRailDestination(icon: Icon(Icons.assignment_return_outlined), selectedIcon: Icon(Icons.assignment_return), label: Text('Kembali')),
      ],
    );
  }

  Widget _buildBottomNavBar() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) => setState(() => _currentIndex = index),
      selectedItemColor: const Color(0xFF2E7D32),
      unselectedItemColor: const Color(0xFF94A3B8),
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Akun'),
        BottomNavigationBarItem(icon: Icon(Icons.menu_book_outlined), activeIcon: Icon(Icons.menu_book), label: 'Buku'),
        BottomNavigationBarItem(icon: Icon(Icons.assignment_outlined), activeIcon: Icon(Icons.assignment), label: 'Pinjaman'),
        BottomNavigationBarItem(icon: Icon(Icons.assignment_return_outlined), activeIcon: Icon(Icons.assignment_return), label: 'Kembali'),
      ],
    );
  }
}