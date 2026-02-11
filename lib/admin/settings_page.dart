import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // State untuk menyimpan preferensi pengguna
  bool _isDarkMode = false;
  bool _notificationsActive = true;
  String _selectedLanguage = 'Indonesia';

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pengaturan Panel',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 24),
          
          _buildSettingsGroup('Akun & Keamanan', [
            _settingsItem(
              Icons.person_outline, 
              'Profil Admin', 
              'Admin Perpus Utama', // Bisa diganti variabel
              onTap: () => _showEditProfileDialog(),
            ),
            _settingsItem(
              Icons.lock_outline, 
              'Ganti Kata Sandi', 
              'Amankan akun Anda',
              onTap: () => _showChangePasswordDialog(),
            ),
          ]),

          const SizedBox(height: 24),

          _buildSettingsGroup('Aplikasi', [
            // Menggunakan trailing Switch untuk Mode Gelap
            _settingsItem(
              Icons.dark_mode_outlined, 
              'Mode Gelap', 
              _isDarkMode ? 'Aktif' : 'Nonaktif',
              trailing: Switch(
                value: _isDarkMode,
                onChanged: (val) => setState(() => _isDarkMode = val),
              ),
            ),
            _settingsItem(
              Icons.notifications_none, 
              'Notifikasi', 
              'Kelola pemberitahuan',
              trailing: Switch(
                value: _notificationsActive,
                onChanged: (val) => setState(() => _notificationsActive = val),
              ),
            ),
            _settingsItem(
              Icons.language, 
              'Bahasa', 
              _selectedLanguage,
              onTap: () => _showLanguagePicker(),
            ),
          ]),

          const SizedBox(height: 24),

          _buildSettingsGroup('Tentang', [
            _settingsItem(Icons.info_outline, 'Versi Aplikasi', 'v1.0.4 Build Stable'),
            _settingsItem(
              Icons.help_outline, 
              'Bantuan & Dukungan', 
              'Hubungi IT Support',
              onTap: () {
                // Contoh aksi: Munculkan SnackBar
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Menghubungi IT Support...'))
                );
              },
            ),
          ]),
        ],
      ),
    );
  }

  // --- WIDGET HELPER ---

  Widget _buildSettingsGroup(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
            ],
          ),
          child: Column(children: items),
        ),
      ],
    );
  }

  Widget _settingsItem(IconData icon, String title, String subtitle, {Widget? trailing, VoidCallback? onTap}) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: Colors.blueGrey),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: trailing ?? const Icon(Icons.chevron_right, size: 20),
    );
  }

  // --- LOGIC FUNCTIONS (Dialogs & Pickers) ---

  void _showLanguagePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: ['Indonesia', 'English', 'Jawa'].map((lang) {
            return ListTile(
              title: Text(lang),
              onTap: () {
                setState(() => _selectedLanguage = lang);
                Navigator.pop(context);
              },
            );
          }).toList(),
        );
      },
    );
  }

  void _showEditProfileDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profil'),
        content: const TextField(decoration: InputDecoration(hintText: "Nama Admin Baru")),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Simpan')),
        ],
      ),
    );
  }

  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ganti Kata Sandi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            TextField(obscureText: true, decoration: InputDecoration(labelText: 'Password Lama')),
            TextField(obscureText: true, decoration: InputDecoration(labelText: 'Password Baru')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Update')),
        ],
      ),
    );
  }
}