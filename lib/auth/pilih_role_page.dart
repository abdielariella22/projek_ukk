import 'package:flutter/material.dart';
import 'login_admin_page.dart';
import 'login_siswa_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Background cerah modern
      body: Stack(
        children: [
          // Dekorasi Background Bulatan (Optional untuk estetika)
          Positioned(
            top: -100,
            right: -100,
            child: CircleAvatar(radius: 150, backgroundColor: Colors.blue.withOpacity(0.05)),
          ),
          
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 50),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Cek lebar layar
                    bool isDesktop = constraints.maxWidth > 700;

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Header Section
                        const Icon(Icons.menu_book_rounded, size: 80, color: Color(0xFF334155)),
                        const SizedBox(height: 24),
                        const Text(
                          'E-Library System',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF1E293B),
                            letterSpacing: -1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Pilih akses masuk untuk melanjutkan',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                        const SizedBox(height: 60),

                        // Grid/Row/Column Responsif
                        isDesktop
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: _buildContent(context, true),
                              )
                            : Column(
                                children: _buildContent(context, false),
                              ),
                        
                        const SizedBox(height: 60),
                        const Text(
                          'Versi 2.0.1 • Perpusnas Digital',
                          style: TextStyle(color: Colors.black26, fontSize: 12),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // List Widget kartu agar bisa digunakan ulang di Row atau Column
  List<Widget> _buildContent(BuildContext context, bool isDesktop) {
    return [
      _roleCard(
        context,
        title: 'Admin Perpustakaan',
        subtitle: 'Dashboard manajemen data',
        icon: Icons.admin_panel_settings_rounded,
        accentColor: const Color(0xFF2563EB),
        targetPage: const AdminLoginPage(),
        isDesktop: isDesktop,
      ),
      SizedBox(
        width: isDesktop ? 30 : 0,
        height: isDesktop ? 0 : 20,
      ),
      _roleCard(
        context,
        title: 'Siswa / Anggota',
        subtitle: 'Cari buku & riwayat pinjam',
        icon: Icons.people_alt_rounded,
        accentColor: const Color(0xFF10B981),
        targetPage: const StudentLoginPage(),
        isDesktop: isDesktop,
      ),
    ];
  }

  Widget _roleCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required Widget targetPage,
    required bool isDesktop,
  }) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => targetPage)),
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: isDesktop ? 320 : double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: accentColor),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black45, fontSize: 14),
            ),
            const SizedBox(height: 24),
            Icon(Icons.arrow_forward_rounded, color: accentColor.withOpacity(0.5)),
          ],
        ),
      ),
    );
  }
}